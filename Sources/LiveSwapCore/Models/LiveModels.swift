import Foundation

public enum LivePerformancePreset: String, CaseIterable, Codable, Sendable {
    case fast
    case balanced
    case quality
    case custom

    public var displayName: String {
        switch self {
        case .fast: return L("model.preset.fast")
        case .balanced: return L("model.preset.balanced")
        case .quality: return L("model.preset.quality")
        case .custom: return L("model.preset.custom")
        }
    }
}

public enum LiveViewMode: String, CaseIterable, Codable, Sendable {
    case aiOnly = "ai"
    case split = "split"
    case rawOnly = "raw"

    public var displayName: String {
        switch self {
        case .aiOnly: return L("model.viewmode.ai")
        case .split: return L("model.viewmode.split")
        case .rawOnly: return L("model.viewmode.raw")
        }
    }
}

public enum RecordingTrackMode: String, CaseIterable, Codable, Sendable {
    case aiOnly = "ai_only"
    case rawOnly = "raw_only"
    case splitSideBySide = "split"
    case multiTrackAll = "multi_track"

    public var displayName: String {
        switch self {
        case .aiOnly: return L("model.track.ai_only")
        case .rawOnly: return L("model.track.raw_only")
        case .splitSideBySide: return L("model.track.split")
        case .multiTrackAll: return L("model.track.multi_track")
        }
    }
}

public enum LiveVideoCodec: String, CaseIterable, Codable, Sendable {
    case h264
    case hevc

    public var displayName: String {
        switch self {
        case .h264: return L("model.codec.h264")
        case .hevc: return L("model.codec.hevc")
        }
    }
}

public struct LiveResolutionOption: Equatable, Sendable {
    public let id: String
    private let titleKey: String
    public let width: Int32
    public let height: Int32
    public let fps: Double

    public var title: String {
        L(titleKey)
    }

    public init(id: String, titleKey: String, width: Int32, height: Int32, fps: Double) {
        self.id = id
        self.titleKey = titleKey
        self.width = width
        self.height = height
        self.fps = fps
    }

    public static let presets: [LiveResolutionOption] = [
        LiveResolutionOption(id: "720p30", titleKey: "model.res.720p30", width: 1280, height: 720, fps: 30),
        LiveResolutionOption(id: "1080p30", titleKey: "model.res.1080p30", width: 1920, height: 1080, fps: 30),
        LiveResolutionOption(id: "540p30", titleKey: "model.res.540p30", width: 960, height: 540, fps: 30),
    ]
}

public struct LiveCameraDeviceInfo: Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct LiveAudioDeviceInfo: Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct LiveSessionConfigDTO: Codable, Equatable, Sendable {
    public var face_swap_enabled: Bool = true
    public var preset: String = "balanced"
    public var swapper_model: String = "simswap_512"
    public var detector_backend: String = "yunet"
    public var pixel_boost: String = "1x"
    public var use_landmarker_68: Bool = false
    public var det_thresh: Double = 0.45
    public var identity_strength: Double = 0.55
    public var use_xseg: Bool = false
    public var xseg_mode: String = "xseg_1"
    public var use_bisenet: Bool = true
    public var bisenet_model: String = "bisenet_18"
    public var preserve_glasses: Bool = true
    public var preserve_eyes: Bool = false
    public var preserve_mouth: Bool = false
    public var mask_feather: Double = 0.30
    public var mask_padding: Int = 4
    public var use_lab_color: Bool = true
    public var lab_color_strength: Double = 0.35
    public var use_poisson_blend: Bool = false
    public var sharpen_amount: Double = 0.15
    public var use_temporal_smoothing: Bool = true
    public var restorer_model: String = "none"
    public var restorer_blend: Double = 0.65
    public var swap_all_faces: Bool = false
    public var restyle_preset: String = "none"
    public var restyle_intensity: Double = 0.75
    public var mirror_output: Bool = false
    public var source_image_paths: [String] = []

    public init() {}

    public mutating func apply(performancePreset: LivePerformancePreset) {
        preset = performancePreset.rawValue
        switch performancePreset {
        case .fast:
            swapper_model = "inswapper_128"
            detector_backend = "yunet"
            pixel_boost = "1x"
            use_landmarker_68 = false
            use_xseg = false
            use_bisenet = true
            bisenet_model = "bisenet_18"
            restorer_model = "none"
        case .balanced:
            swapper_model = "simswap_512"
            detector_backend = "yunet"
            pixel_boost = "1x"
            use_landmarker_68 = false
            use_xseg = false
            use_bisenet = true
            bisenet_model = "bisenet_18"
            restorer_model = "none"
        case .quality:
            swapper_model = "hyperswap_1a_256"
            detector_backend = "buffalo_l"
            pixel_boost = "1x"
            use_landmarker_68 = true
            use_xseg = true
            xseg_mode = "xseg_1"
            use_bisenet = true
            bisenet_model = "bisenet_34"
            restorer_model = "none"
        case .custom:
            break
        }
    }
}

public struct LiveStatsDTO: Codable, Sendable {
    public let frames_processed: Int
    public let elapsed_ms: Double
    public let fps: Double
    public let swapped_faces: Int
    public let width: Int
    public let height: Int
    public let has_source_identity: Bool
    public let face_swap_enabled: Bool
    public let swapper_model: String
    public let restyle_preset: String
    public let frame_seq: Int
    public let stream_urls: [String: String]?
}

public struct RestylePresetDTO: Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let description: String
}

public struct LivePresetsResponseDTO: Codable, Sendable {
    public let restyle_presets: [RestylePresetDTO]
}

public struct ReferenceFaceItemDTO: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let image_paths: [String]
    public let thumbnail_b64: String
    public let created_at: String
}

public struct ReferenceLibraryListResponseDTO: Codable, Sendable {
    public let items: [ReferenceFaceItemDTO]
}

public struct ReferenceLibraryAddResponseDTO: Codable, Sendable {
    public let ok: Bool
    public let item: ReferenceFaceItemDTO?
    public let error: String?
}

public struct LiveRecordingEntry: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let createdAtISO: String
    public let trackMode: RecordingTrackMode
    public let directoryPath: String
    public let primaryFilePath: String
    public let durationSec: Double
}

public struct LiveDecodedResponseFrame: Sendable {
    public let flags: UInt32
    public let width: UInt32
    public let height: UInt32
    public let elapsedMs: Float
    public let swappedFaces: UInt32
    public let fps: Float
    public let jpegData: Data
}

/// Python `/live/ws` ikili akışı için LSF1 / LSR1 paketleme ve çözümleme katmanı.
public enum LiveBinaryFrameCodec {
    private static let reqMagic: [UInt8] = Array("LSF1".utf8)
    private static let respMagic: [UInt8] = Array("LSR1".utf8)
    public static let requestHeaderSize = 16
    public static let responseHeaderSize = 28

    public static func packRequest(payload: Data, flags: UInt32 = 0, width: UInt32 = 0, height: UInt32 = 0) -> Data {
        var packet = Data(capacity: requestHeaderSize + payload.count)
        packet.append(contentsOf: reqMagic)
        appendUInt32LE(&packet, flags)
        appendUInt32LE(&packet, width)
        appendUInt32LE(&packet, height)
        packet.append(payload)
        return packet
    }

    public static func unpackResponse(_ data: Data) -> LiveDecodedResponseFrame? {
        guard data.count > responseHeaderSize else { return nil }
        guard Array(data.prefix(4)) == respMagic else { return nil }
        let flags = readUInt32LE(data, offset: 4)
        let width = readUInt32LE(data, offset: 8)
        let height = readUInt32LE(data, offset: 12)
        let elapsedMs = Float(bitPattern: readUInt32LE(data, offset: 16))
        let swappedFaces = readUInt32LE(data, offset: 20)
        let fps = Float(bitPattern: readUInt32LE(data, offset: 24))
        let jpegData = data.subdata(in: responseHeaderSize..<data.count)
        return LiveDecodedResponseFrame(
            flags: flags,
            width: width,
            height: height,
            elapsedMs: elapsedMs,
            swappedFaces: swappedFaces,
            fps: fps,
            jpegData: jpegData
        )
    }

    private static func appendUInt32LE(_ data: inout Data, _ value: UInt32) {
        var le = value.littleEndian
        withUnsafeBytes(of: &le) { data.append(contentsOf: $0) }
    }

    private static func readUInt32LE(_ data: Data, offset: Int) -> UInt32 {
        var raw: UInt32 = 0
        _ = withUnsafeMutableBytes(of: &raw) { dst in
            data.copyBytes(to: dst, from: offset..<(offset + 4))
        }
        return UInt32(littleEndian: raw)
    }
}
