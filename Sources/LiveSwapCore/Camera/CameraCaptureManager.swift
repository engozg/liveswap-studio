import AppKit
import AVFoundation
import CoreImage
import CoreMedia
import CoreVideo
import Foundation
import ImageIO
import UniformTypeIdentifiers
import os

public enum CameraAuthorizationState: Sendable {
    case authorized
    case notDetermined
    case deniedOrRestricted
}

/// Gerçek zamanlı AVCaptureSession kamera ve mikrofon yöneticisi.
public final class CameraCaptureManager: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, AVCaptureAudioDataOutputSampleBufferDelegate {
    private static let logger = Logger(subsystem: "com.enginozguz.liveswap.studio", category: "CameraCapture")

    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "com.enginozguz.liveswap.camera.session")
    private let sampleQueue = DispatchQueue(label: "com.enginozguz.liveswap.camera.samples", qos: .userInteractive)
    private let ciContext = CIContext(options: [.useSoftwareRenderer: false])

    private var videoInput: AVCaptureDeviceInput?
    private var audioInput: AVCaptureDeviceInput?
    private let videoOutput = AVCaptureVideoDataOutput()
    private let audioOutput = AVCaptureAudioDataOutput()

    public private(set) var isRunning: Bool = false
    public private(set) var currentResolution: LiveResolutionOption = LiveResolutionOption.presets[0]

    public var onVideoFrame: ((_ pixelBuffer: CVPixelBuffer, _ pts: CMTime, _ jpegData: Data) -> Void)?
    public var onAudioSampleBuffer: ((_ sampleBuffer: CMSampleBuffer) -> Void)?
    public var onRuntimeError: ((_ message: String) -> Void)?

    public override init() {
        super.init()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSessionRuntimeError(_:)),
            name: .AVCaptureSessionRuntimeError,
            object: session
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
        videoOutput.setSampleBufferDelegate(nil, queue: nil)
        audioOutput.setSampleBufferDelegate(nil, queue: nil)
        let capSession = session
        sessionQueue.async {
            if capSession.isRunning {
                capSession.stopRunning()
            }
        }
    }

    public static func availableCameras() -> [LiveCameraDeviceInfo] {
        var types: [AVCaptureDevice.DeviceType] = [.builtInWideAngleCamera, .external]
        if #available(macOS 14.0, *) {
            types.append(.continuityCamera)
        }
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: types,
            mediaType: .video,
            position: .unspecified
        )
        return discovery.devices
            .filter { !$0.localizedName.localizedCaseInsensitiveContains("LiveSwap") }
            .map { LiveCameraDeviceInfo(id: $0.uniqueID, name: $0.localizedName) }
    }

    public static func availableMicrophones() -> [LiveAudioDeviceInfo] {
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.microphone, .external],
            mediaType: .audio,
            position: .unspecified
        )
        return discovery.devices.map { LiveAudioDeviceInfo(id: $0.uniqueID, name: $0.localizedName) }
    }

    public static func cameraAuthorizationState() -> CameraAuthorizationState {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return .authorized
        case .notDetermined:
            return .notDetermined
        case .denied, .restricted:
            return .deniedOrRestricted
        @unknown default:
            return .deniedOrRestricted
        }
    }

    public static func requestCameraPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default:
            return false
        }
    }

    public static func requestMicrophonePermissionIfNeeded() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .audio)
        default:
            return false
        }
    }

    public static func openCameraPrivacySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
            NSWorkspace.shared.open(url)
        }
    }

    public func start(
        cameraID: String?,
        microphoneID: String?,
        resolution: LiveResolutionOption,
        includeMicrophone: Bool
    ) throws {
        let devices = Self.availableCameras()
        guard let targetCamID = cameraID ?? devices.first?.id,
              let camDevice = AVCaptureDevice(uniqueID: targetCamID) else {
            throw NSError(
                domain: "LiveSwapCamera",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Kullanılabilir kamera cihazı bulunamadı."]
            )
        }

        currentResolution = resolution
        try sessionQueue.sync {
            if session.isRunning {
                session.stopRunning()
            }

            session.beginConfiguration()
            var committed = false
            defer {
                if !committed {
                    session.commitConfiguration()
                }
            }

            if resolution.width >= 1920, session.canSetSessionPreset(.hd1920x1080) {
                session.sessionPreset = .hd1920x1080
            } else if resolution.width >= 1280, session.canSetSessionPreset(.hd1280x720) {
                session.sessionPreset = .hd1280x720
            } else if session.canSetSessionPreset(.qHD960x540) {
                session.sessionPreset = .qHD960x540
            } else if session.canSetSessionPreset(.high) {
                session.sessionPreset = .high
            }

            if let oldVideo = videoInput {
                session.removeInput(oldVideo)
                videoInput = nil
            }
            if let oldAudio = audioInput {
                session.removeInput(oldAudio)
                audioInput = nil
            }
            if session.outputs.contains(videoOutput) {
                session.removeOutput(videoOutput)
            }
            if session.outputs.contains(audioOutput) {
                session.removeOutput(audioOutput)
            }

            let newVideoInput = try AVCaptureDeviceInput(device: camDevice)
            guard session.canAddInput(newVideoInput) else {
                throw NSError(
                    domain: "LiveSwapCamera",
                    code: 2,
                    userInfo: [NSLocalizedDescriptionKey: "Seçilen kamera akışa bağlanamadı."]
                )
            }
            session.addInput(newVideoInput)
            videoInput = newVideoInput

            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
            videoOutput.setSampleBufferDelegate(self, queue: sampleQueue)
            guard session.canAddOutput(videoOutput) else {
                throw NSError(
                    domain: "LiveSwapCamera",
                    code: 3,
                    userInfo: [NSLocalizedDescriptionKey: "Video yakalama çıkışı kamera oturumuna eklenemedi."]
                )
            }
            session.addOutput(videoOutput)

            if includeMicrophone,
               AVCaptureDevice.authorizationStatus(for: .audio) == .authorized,
               let micID = microphoneID ?? Self.availableMicrophones().first?.id,
               let micDevice = AVCaptureDevice(uniqueID: micID),
               let newAudioInput = try? AVCaptureDeviceInput(device: micDevice),
               session.canAddInput(newAudioInput) {
                session.addInput(newAudioInput)
                audioInput = newAudioInput
                audioOutput.setSampleBufferDelegate(self, queue: sampleQueue)
                if session.canAddOutput(audioOutput) {
                    session.addOutput(audioOutput)
                }
            }

            session.commitConfiguration()
            committed = true
        }

        let capSession = session
        sessionQueue.async {
            if !capSession.isRunning {
                capSession.startRunning()
            }
        }
        isRunning = true
        Self.logger.info("Kamera yakalama başlatıldı: \(camDevice.localizedName, privacy: .public)")
    }

    public func stop() {
        isRunning = false
        videoOutput.setSampleBufferDelegate(nil, queue: nil)
        audioOutput.setSampleBufferDelegate(nil, queue: nil)
        let capSession = session
        sessionQueue.async {
            if capSession.isRunning {
                capSession.stopRunning()
            }
        }
    }

    public func makeCGImage(from pixelBuffer: CVPixelBuffer) -> CGImage? {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        return ciContext.createCGImage(ciImage, from: ciImage.extent)
    }

    public func encodeJPEG(from pixelBuffer: CVPixelBuffer, quality: CGFloat = 0.85) -> Data? {
        guard let cgImage = makeCGImage(from: pixelBuffer) else { return nil }
        let data = NSMutableData()
        guard let dest = CGImageDestinationCreateWithData(
            data,
            UTType.jpeg.identifier as CFString,
            1,
            nil
        ) else {
            return nil
        }
        let props: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: quality]
        CGImageDestinationAddImage(dest, cgImage, props as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { return nil }
        return data as Data
    }

    public func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        if output === audioOutput {
            onAudioSampleBuffer?(sampleBuffer)
            return
        }
        guard output === videoOutput,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        let pts = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
        if let jpegData = encodeJPEG(from: pixelBuffer, quality: 0.85) {
            onVideoFrame?(pixelBuffer, pts, jpegData)
        }
    }

    @objc private func handleSessionRuntimeError(_ notification: Notification) {
        let err = notification.userInfo?[AVCaptureSessionErrorKey] as? NSError
        let msg = err?.localizedDescription ?? "Bilinmeyen kamera akış hatası"
        Self.logger.error("Kamera oturumu çalışma hatası: \(msg, privacy: .public)")
        onRuntimeError?("Kamera akış hatası: \(msg)")
    }
}
