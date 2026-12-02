import AppKit
import AVFoundation
import CoreGraphics
import CoreMedia
import CoreVideo
import Foundation
import os

private final class SingleTrackWriter: @unchecked Sendable {
    let url: URL
    let writer: AVAssetWriter
    let videoInput: AVAssetWriterInput
    let adaptor: AVAssetWriterInputPixelBufferAdaptor
    var audioInput: AVAssetWriterInput?
    let width: Int
    let height: Int
    private let writeQueue = DispatchQueue(label: "com.enginozguz.liveswap.trackwriter")
    var hasStarted = false
    var lastErrorMessage: String?

    init(url: URL, width: Int, height: Int, codec: LiveVideoCodec, includeAudio: Bool) throws {
        self.url = url
        self.width = width
        self.height = height
        if FileManager.default.fileExists(atPath: url.path) {
            try FileManager.default.removeItem(at: url)
        }
        self.writer = try AVAssetWriter(outputURL: url, fileType: .mp4)

        let codecType: AVVideoCodecType = (codec == .hevc) ? .hevc : .h264
        let bitrate = max(4_000_000, width * height * 6)
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: codecType,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: bitrate,
                AVVideoExpectedSourceFrameRateKey: 30,
            ],
        ]
        self.videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        self.videoInput.expectsMediaDataInRealTime = true

        let attrs: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
        ]
        self.adaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: videoInput,
            sourcePixelBufferAttributes: attrs
        )

        guard writer.canAdd(videoInput) else {
            throw NSError(
                domain: "LiveSwapRecorder",
                code: 10,
                userInfo: [NSLocalizedDescriptionKey: "Video kayıt hattı eklenemedi: \(url.lastPathComponent)"]
            )
        }
        writer.add(videoInput)

        if includeAudio {
            let audioSettings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 48_000,
                AVNumberOfChannelsKey: 1,
                AVEncoderBitRateKey: 128_000,
            ]
            let aInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
            aInput.expectsMediaDataInRealTime = true
            if writer.canAdd(aInput) {
                writer.add(aInput)
                self.audioInput = aInput
            }
        }
    }

    func appendVideo(cgImage: CGImage, pts: CMTime) {
        writeQueue.sync {
            if writer.status == .unknown {
                if !writer.startWriting() {
                    lastErrorMessage = "startWriting başarısız: \(writer.error?.localizedDescription ?? "bilinmiyor")"
                    return
                }
                writer.startSession(atSourceTime: pts)
                hasStarted = true
            }
            guard writer.status == .writing, hasStarted else {
                if let err = writer.error {
                    lastErrorMessage = "writer durumu (\(writer.status.rawValue)): \(err.localizedDescription)"
                }
                return
            }
            if !videoInput.isReadyForMoreMediaData {
                return
            }
            guard let buffer = makePixelBuffer(from: cgImage, width: width, height: height, pool: adaptor.pixelBufferPool) else {
                lastErrorMessage = "CVPixelBuffer oluşturulamadı"
                return
            }
            if !adaptor.append(buffer, withPresentationTime: pts) {
                lastErrorMessage = "kare eklenemedi: \(writer.error?.localizedDescription ?? "bilinmiyor")"
            }
        }
    }

    func appendAudio(_ sampleBuffer: CMSampleBuffer) {
        writeQueue.async { [self] in
            guard writer.status == .writing, hasStarted,
                  let audioInput, audioInput.isReadyForMoreMediaData else { return }
            audioInput.append(sampleBuffer)
        }
    }

    func finish() async {
        let shouldFinish = writeQueue.sync { () -> Bool in
            guard writer.status == .writing else {
                if let err = writer.error {
                    lastErrorMessage = "finish öncesi hata: \(err.localizedDescription)"
                }
                return false
            }
            videoInput.markAsFinished()
            audioInput?.markAsFinished()
            return true
        }
        guard shouldFinish else { return }
        await withCheckedContinuation { continuation in
            writer.finishWriting {
                if let err = self.writer.error {
                    self.lastErrorMessage = "finishWriting hatası: \(err.localizedDescription)"
                }
                continuation.resume()
            }
        }
    }

    private func makePixelBuffer(
        from cgImage: CGImage,
        width: Int,
        height: Int,
        pool: CVPixelBufferPool?
    ) -> CVPixelBuffer? {
        var pixelBufferOut: CVPixelBuffer?
        if let pool {
            CVPixelBufferPoolCreatePixelBuffer(kCFAllocatorDefault, pool, &pixelBufferOut)
        } else {
            let attrs: [String: Any] = [
                kCVPixelBufferCGImageCompatibilityKey as String: true,
                kCVPixelBufferCGBitmapContextCompatibilityKey as String: true,
            ]
            CVPixelBufferCreate(
                kCFAllocatorDefault,
                width,
                height,
                kCVPixelFormatType_32BGRA,
                attrs as CFDictionary,
                &pixelBufferOut
            )
        }
        guard let pb = pixelBufferOut else { return nil }
        CVPixelBufferLockBaseAddress(pb, [])
        defer { CVPixelBufferUnlockBaseAddress(pb, []) }

        guard let baseAddr = CVPixelBufferGetBaseAddress(pb),
              let ctx = CGContext(
                data: baseAddr,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: CVPixelBufferGetBytesPerRow(pb),
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
              ) else {
            return nil
        }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return pb
    }
}

/// Hardware VideoToolbox (`H.264` / `HEVC`) tabanlı tek/çok kanallı canlı MP4 kaydedici.
public final class LiveMultiTrackRecorder: @unchecked Sendable {
    private static let logger = Logger(subsystem: "com.enginozguz.liveswap.studio", category: "MultiTrackRecorder")

    private let lock = NSLock()
    private let rootDirectory: URL
    private let historyURL: URL

    private var activeWriters: [String: SingleTrackWriter] = [:]
    private var activeDirectory: URL?
    private var activePrimaryURL: URL?
    private var activeMode: RecordingTrackMode = .aiOnly
    private var startDate: Date?
    public private(set) var isRecording: Bool = false
    public private(set) var lastRecorderError: String?

    public init(rootDirectory: URL? = nil) {
        let defaultDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Movies", isDirectory: true)
            .appendingPathComponent("LiveSwapStudio", isDirectory: true)
        self.rootDirectory = rootDirectory ?? defaultDir
        try? FileManager.default.createDirectory(at: self.rootDirectory, withIntermediateDirectories: true)
        self.historyURL = self.rootDirectory.appendingPathComponent("manifest.json")
    }

    public func startRecording(
        mode: RecordingTrackMode,
        width: Int,
        height: Int,
        codec: LiveVideoCodec,
        includeAudio: Bool,
        customOutputURL: URL? = nil
    ) throws -> URL {
        lock.lock()
        defer { lock.unlock() }
        if isRecording {
            throw NSError(
                domain: "LiveSwapRecorder",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Kayıt zaten devam ediyor."]
            )
        }

        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let folderName = "Kayit_\(fmt.string(from: Date()))"
        let sessionDir = customOutputURL?.deletingLastPathComponent() ?? rootDirectory.appendingPathComponent(folderName, isDirectory: true)
        try FileManager.default.createDirectory(at: sessionDir, withIntermediateDirectories: true)

        var writers: [String: SingleTrackWriter] = [:]
        var primaryURL: URL

        switch mode {
        case .aiOnly:
            let url = customOutputURL ?? sessionDir.appendingPathComponent("ai.mp4")
            writers["ai"] = try SingleTrackWriter(url: url, width: width, height: height, codec: codec, includeAudio: includeAudio)
            primaryURL = url
        case .rawOnly:
            let url = customOutputURL ?? sessionDir.appendingPathComponent("camera.mp4")
            writers["raw"] = try SingleTrackWriter(url: url, width: width, height: height, codec: codec, includeAudio: includeAudio)
            primaryURL = url
        case .splitSideBySide:
            let url = customOutputURL ?? sessionDir.appendingPathComponent("split.mp4")
            writers["split"] = try SingleTrackWriter(url: url, width: width, height: height, codec: codec, includeAudio: includeAudio)
            primaryURL = url
        case .multiTrackAll:
            let aiURL = sessionDir.appendingPathComponent("ai.mp4")
            let rawURL = sessionDir.appendingPathComponent("camera.mp4")
            let splitURL = sessionDir.appendingPathComponent("split.mp4")
            writers["ai"] = try SingleTrackWriter(url: aiURL, width: width, height: height, codec: codec, includeAudio: includeAudio)
            writers["raw"] = try SingleTrackWriter(url: rawURL, width: width, height: height, codec: codec, includeAudio: false)
            writers["split"] = try SingleTrackWriter(url: splitURL, width: width, height: height, codec: codec, includeAudio: includeAudio)
            primaryURL = aiURL
        }

        self.activeWriters = writers
        self.activeDirectory = sessionDir
        self.activePrimaryURL = primaryURL
        self.activeMode = mode
        self.startDate = Date()
        self.isRecording = true
        Self.logger.info("Canlı kayıt başlatıldı (\(mode.rawValue, privacy: .public)): \(sessionDir.path, privacy: .public)")
        return sessionDir
    }

    public func appendFrames(rawImage: CGImage?, aiImage: CGImage?, pts: CMTime) {
        lock.lock()
        guard isRecording else {
            lock.unlock()
            return
        }
        let writers = activeWriters
        lock.unlock()

        let effectiveAI = aiImage ?? rawImage
        let effectiveRaw = rawImage ?? aiImage

        if let w = writers["ai"], let img = effectiveAI {
            w.appendVideo(cgImage: img, pts: pts)
        }
        if let w = writers["raw"], let img = effectiveRaw {
            w.appendVideo(cgImage: img, pts: pts)
        }
        if let w = writers["split"], let raw = effectiveRaw, let ai = effectiveAI {
            if let splitImg = Self.composeSplitImage(raw: raw, ai: ai, width: w.width, height: w.height) {
                w.appendVideo(cgImage: splitImg, pts: pts)
            }
        }
    }

    public func appendAudio(_ sampleBuffer: CMSampleBuffer) {
        lock.lock()
        guard isRecording else {
            lock.unlock()
            return
        }
        let writers = activeWriters
        lock.unlock()
        for writer in writers.values {
            writer.appendAudio(sampleBuffer)
        }
    }

    public func stopRecording() async -> LiveRecordingEntry? {
        let state: (writers: [SingleTrackWriter], dir: URL, primary: URL, mode: RecordingTrackMode, started: Date)? = lock.withLock {
            guard isRecording else { return nil }
            let captured = (
                writers: Array(activeWriters.values),
                dir: activeDirectory ?? rootDirectory,
                primary: activePrimaryURL ?? (activeDirectory ?? rootDirectory).appendingPathComponent("ai.mp4"),
                mode: activeMode,
                started: startDate ?? Date()
            )
            activeWriters = [:]
            activeDirectory = nil
            activePrimaryURL = nil
            startDate = nil
            isRecording = false
            return captured
        }
        guard let state else { return nil }

        for writer in state.writers {
            await writer.finish()
            if let errMsg = writer.lastErrorMessage {
                Self.logger.error("Kayıt uyarısı (\(writer.url.lastPathComponent, privacy: .public)): \(errMsg, privacy: .public)")
                lastRecorderError = errMsg
            }
        }

        let duration = max(0.0, Date().timeIntervalSince(state.started))
        let entry = LiveRecordingEntry(
            id: UUID().uuidString.prefix(8).lowercased(),
            createdAtISO: ISO8601DateFormatter().string(from: state.started),
            trackMode: state.mode,
            directoryPath: state.dir.path,
            primaryFilePath: state.primary.path,
            durationSec: duration
        )
        appendHistoryEntry(entry)
        Self.logger.info("Canlı kayıt tamamlandı: \(state.primary.path, privacy: .public) (\(String(format: "%.1f", duration)) sn)")
        return entry
    }

    public func loadHistory() -> [LiveRecordingEntry] {
        guard let data = try? Data(contentsOf: historyURL),
              let items = try? JSONDecoder().decode([LiveRecordingEntry].self, from: data) else {
            return []
        }
        return items.filter { FileManager.default.fileExists(atPath: $0.primaryFilePath) }
    }

    private func appendHistoryEntry(_ entry: LiveRecordingEntry) {
        var list = loadHistory()
        list.insert(entry, at: 0)
        if list.count > 40 {
            list = Array(list.prefix(40))
        }
        if let data = try? JSONEncoder().encode(list) {
            try? data.write(to: historyURL, options: .atomic)
        }
    }

    public func captureSnapshot(image: CGImage) throws -> URL {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let url = rootDirectory.appendingPathComponent("Foto_\(fmt.string(from: Date())).png")
        let rep = NSBitmapImageRep(cgImage: image)
        guard let pngData = rep.representation(using: .png, properties: [:]) else {
            throw NSError(
                domain: "LiveSwapRecorder",
                code: 12,
                userInfo: [NSLocalizedDescriptionKey: "Anlık fotoğraf PNG formatına kodlanamadı."]
            )
        }
        try pngData.write(to: url)
        return url
    }

    private static func composeSplitImage(raw: CGImage, ai: CGImage, width: Int, height: Int) -> CGImage? {
        guard let ctx = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ) else {
            return nil
        }
        let full = CGRect(x: 0, y: 0, width: width, height: height)
        ctx.draw(ai, in: full)
        ctx.saveGState()
        ctx.clip(to: CGRect(x: 0, y: 0, width: CGFloat(width) * 0.5, height: CGFloat(height)))
        ctx.draw(raw, in: full)
        ctx.restoreGState()

        ctx.setStrokeColor(NSColor(srgbRed: 0.25, green: 0.85, blue: 1.0, alpha: 0.9).cgColor)
        ctx.setLineWidth(2.0)
        ctx.move(to: CGPoint(x: CGFloat(width) * 0.5, y: 0))
        ctx.addLine(to: CGPoint(x: CGFloat(width) * 0.5, y: CGFloat(height)))
        ctx.strokePath()
        return ctx.makeImage()
    }
}
