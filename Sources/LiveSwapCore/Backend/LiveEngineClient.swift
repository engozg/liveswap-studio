import Foundation
import os

public enum LiveEngineClientError: LocalizedError {
    case backendNotStarted
    case pythonNotFound(String)
    case serverError(String)

    public var errorDescription: String? {
        switch self {
        case .backendNotStarted:
            return "Gerçek zamanlı AI motoru başlatılamadı. Python sanal ortamını kontrol edin."
        case .pythonNotFound(let path):
            return "Python sanal ortamı bulunamadı: \(path)"
        case .serverError(let detail):
            return "Canlı AI sunucu hatası: \(detail)"
        }
    }
}

public struct LiveHealthResponse: Codable, Sendable {
    public let status: String
    public let loaded_models: [String]
}

/// Port 8795 üzerinden paylaşımlı `FaceForge/LiveSwap` Python Warm Engine ve WebSocket akışını yönetir.
public final class LiveEngineClient: @unchecked Sendable {
    public static let shared = LiveEngineClient()
    private static let logger = Logger(subsystem: "com.enginozguz.liveswap.studio", category: "LiveEngineClient")

    public let port: Int = 8795
    public let pythonExecutable = "/Users/enginozguz/ComfyUI-Installs/ComfyUI/ComfyUI/.venv/bin/python"

    private let session: URLSession
    private var ownedServerProcess: Process?
    private var wsTask: URLSessionWebSocketTask?
    private let wsLock = NSLock()
    private var isFrameInFlight = false
    private var receiveLoopRunning = false

    public var onDecodedFrame: ((_ frame: LiveDecodedResponseFrame) -> Void)?
    public var onStreamError: ((_ message: String) -> Void)?

    public var baseURL: URL {
        URL(string: "http://127.0.0.1:\(port)")!
    }

    public var webSocketURL: URL {
        URL(string: "ws://127.0.0.1:\(port)/live/ws")!
    }

    public func virtualCameraStreamURL(mode: String = "ai") -> URL {
        URL(string: "http://127.0.0.1:\(port)/live/stream.mjpg?mode=\(mode)")!
    }

    private init() {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 60
        cfg.timeoutIntervalForResource = 600
        self.session = URLSession(configuration: cfg)
    }

    public func resolveEngineRootURL() -> URL {
        if let resURL = Bundle.main.resourceURL?.appendingPathComponent("Engine", isDirectory: true),
           FileManager.default.fileExists(atPath: resURL.appendingPathComponent("backend/server.py").path) {
            return resURL
        }
        return URL(fileURLWithPath: "/Users/enginozguz/EKLENTI_GELISTIR_ANALIZ_ET/FaceForgeStudio", isDirectory: true)
    }

    public func ensureBackendRunning() async throws {
        if (try? await fetchHealth()) != nil {
            return
        }
        guard FileManager.default.isExecutableFile(atPath: pythonExecutable) else {
            throw LiveEngineClientError.pythonNotFound(pythonExecutable)
        }

        let engineRoot = resolveEngineRootURL()
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: pythonExecutable)
        proc.arguments = ["-m", "backend.server"]
        proc.currentDirectoryURL = engineRoot

        var env = ProcessInfo.processInfo.environment
        env["FACEFORGE_PORT"] = "\(port)"
        env["PYTHONPATH"] = engineRoot.path
        env["PYTHONUNBUFFERED"] = "1"
        proc.environment = env

        let logURL = FileManager.default.temporaryDirectory.appendingPathComponent("liveswap_backend.log")
        FileManager.default.createFile(atPath: logURL.path, contents: nil)
        if let fh = try? FileHandle(forWritingTo: logURL) {
            proc.standardOutput = fh
            proc.standardError = fh
        }

        try proc.run()
        self.ownedServerProcess = proc
        Self.logger.info("Canlı AI motoru başlatılıyor (kök: \(engineRoot.path, privacy: .public))...")

        for _ in 0..<45 {
            if (try? await fetchHealth()) != nil {
                Self.logger.info("Canlı AI motoru hazır (port \(self.port)).")
                return
            }
            try await Task.sleep(nanoseconds: 250_000_000)
        }
        throw LiveEngineClientError.backendNotStarted
    }

    public func stopOwnedBackend() {
        disconnectStream()
        if let proc = ownedServerProcess, proc.isRunning {
            proc.terminate()
            Self.logger.info("LiveSwap tarafından başlatılan arka uç motoru kapatıldı.")
        }
        ownedServerProcess = nil
    }

    public func connectStream() {
        wsLock.lock()
        let existing = wsTask
        wsLock.unlock()
        if existing != nil { return }

        let task = session.webSocketTask(with: webSocketURL)
        task.maximumMessageSize = 32 * 1024 * 1024
        wsLock.lock()
        wsTask = task
        isFrameInFlight = false
        receiveLoopRunning = true
        wsLock.unlock()

        task.resume()
        Self.logger.info("Canlı WebSocket akışı bağlandı: \(self.webSocketURL.absoluteString, privacy: .public)")
        pumpReceive(task: task)
    }

    public func disconnectStream() {
        wsLock.lock()
        let task = wsTask
        wsTask = nil
        isFrameInFlight = false
        receiveLoopRunning = false
        wsLock.unlock()
        task?.cancel(with: .normalClosure, reason: nil)
    }

    /// Geri basınç (backpressure): Önceki kare işleniyorsa yeni kareyi bekletmeden atar, sıfır birikimli gecikme sağlar.
    public func sendFrameIfReady(jpegData: Data, width: UInt32, height: UInt32) {
        wsLock.lock()
        guard let task = wsTask, !isFrameInFlight else {
            wsLock.unlock()
            return
        }
        isFrameInFlight = true
        wsLock.unlock()

        let packet = LiveBinaryFrameCodec.packRequest(payload: jpegData, flags: 0, width: width, height: height)
        task.send(.data(packet)) { [weak self] err in
            guard let self else { return }
            if let err {
                self.wsLock.lock()
                self.isFrameInFlight = false
                self.wsLock.unlock()
                self.onStreamError?("WebSocket gönderim hatası: \(err.localizedDescription)")
            }
        }
    }

    private func pumpReceive(task: URLSessionWebSocketTask) {
        task.receive { [weak self] result in
            guard let self else { return }
            self.wsLock.lock()
            let active = (self.wsTask === task) && self.receiveLoopRunning
            self.isFrameInFlight = false
            self.wsLock.unlock()
            guard active else { return }

            switch result {
            case .success(let message):
                switch message {
                case .data(let data):
                    if let decoded = LiveBinaryFrameCodec.unpackResponse(data) {
                        self.onDecodedFrame?(decoded)
                    }
                case .string(let text):
                    if let data = text.data(using: .utf8),
                       let obj = try? JSONDecoder().decode([String: String].self, from: data),
                       let err = obj["error"] {
                        self.onStreamError?(err)
                    }
                @unknown default:
                    break
                }
                self.pumpReceive(task: task)
            case .failure(let error):
                self.onStreamError?("WebSocket akış bağlantısı kesildi: \(error.localizedDescription)")
                self.disconnectStream()
            }
        }
    }

    // MARK: - REST Denetim API'leri

    public func fetchHealth() async throws -> LiveHealthResponse {
        try await getJSON(path: "/health")
    }

    public func fetchPresets() async throws -> [RestylePresetDTO] {
        let resp: LivePresetsResponseDTO = try await getJSON(path: "/live/presets")
        return resp.restyle_presets
    }

    public func fetchStats() async throws -> LiveStatsDTO {
        try await getJSON(path: "/live/stats")
    }

    public func updateConfig(_ config: LiveSessionConfigDTO) async throws -> LiveSessionConfigDTO {
        struct Resp: Codable {
            let ok: Bool?
            let config: LiveSessionConfigDTO?
            let error: String?
        }
        let resp: Resp = try await postJSON(path: "/live/config", body: config)
        return resp.config ?? config
    }

    public func listReferences() async throws -> [ReferenceFaceItemDTO] {
        let resp: ReferenceLibraryListResponseDTO = try await getJSON(path: "/live/references")
        return resp.items
    }

    public func addReference(name: String, imagePaths: [String]) async throws -> ReferenceFaceItemDTO {
        struct Req: Codable {
            let name: String
            let image_paths: [String]
        }
        let resp: ReferenceLibraryAddResponseDTO = try await postJSON(
            path: "/live/references",
            body: Req(name: name, image_paths: imagePaths)
        )
        guard resp.ok == true, let item = resp.item else {
            throw LiveEngineClientError.serverError(resp.error ?? "Referans eklenemedi.")
        }
        return item
    }

    public func deleteReference(id: String) async throws {
        var req = URLRequest(url: baseURL.appendingPathComponent("live/references/\(id)"))
        req.httpMethod = "DELETE"
        let (data, response) = try await session.data(for: req)
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            let msg = String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"
            throw LiveEngineClientError.serverError(msg)
        }
    }

    private func getJSON<T: Decodable>(path: String) async throws -> T {
        let url = baseURL.appendingPathComponent(path.trimmingCharacters(in: CharacterSet(charactersIn: "/")))
        let (data, response) = try await session.data(from: url)
        return try decode(data: data, response: response)
    }

    private func postJSON<Body: Encodable, T: Decodable>(path: String, body: Body) async throws -> T {
        let url = baseURL.appendingPathComponent(path.trimmingCharacters(in: CharacterSet(charactersIn: "/")))
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(body)
        let (data, response) = try await session.data(for: req)
        return try decode(data: data, response: response)
    }

    private func decode<T: Decodable>(data: Data, response: URLResponse) throws -> T {
        if let http = response as? HTTPURLResponse, http.statusCode >= 400 {
            if let dict = try? JSONDecoder().decode([String: String].self, from: data),
               let err = dict["error"] {
                throw LiveEngineClientError.serverError(err)
            }
            throw LiveEngineClientError.serverError("HTTP \(http.statusCode)")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
