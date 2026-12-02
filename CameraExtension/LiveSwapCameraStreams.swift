import CoreMedia
import CoreMediaIO
import CoreVideo
import Foundation

public final class LiveSwapCameraSourceStreamSource: NSObject, CMIOExtensionStreamSource {
    public private(set) var stream: CMIOExtensionStream!
    private let supportedFormat: CMIOExtensionStreamFormat
    private var streamingClients = 0

    public init(localizedName: String, direction: CMIOExtensionStream.Direction) {
        var formatDesc: CMFormatDescription?
        CMVideoFormatDescriptionCreate(
            allocator: kCFAllocatorDefault,
            codecType: kCVPixelFormatType_32BGRA,
            width: 1280,
            height: 720,
            extensions: nil,
            formatDescriptionOut: &formatDesc
        )
        self.supportedFormat = CMIOExtensionStreamFormat(
            formatDescription: formatDesc!,
            maxFrameDuration: CMTime(value: 1, timescale: 30),
            minFrameDuration: CMTime(value: 1, timescale: 30),
            validFrameDurations: nil
        )
        super.init()
        let streamID = UUID(uuidString: "A4B12F10-1234-4D1A-8E11-223344556601")!
        self.stream = CMIOExtensionStream(localizedName: localizedName, streamID: streamID, direction: direction, clockType: .hostTime, source: self)
    }

    public var formats: [CMIOExtensionStreamFormat] { [supportedFormat] }
    public var availableProperties: Set<CMIOExtensionProperty> { [.streamActiveFormatIndex, .streamFrameDuration] }

    public func streamProperties(forProperties properties: Set<CMIOExtensionProperty>) throws -> CMIOExtensionStreamProperties {
        let props = CMIOExtensionStreamProperties(dictionary: [:])
        if properties.contains(.streamActiveFormatIndex) { props.activeFormatIndex = 0 }
        if properties.contains(.streamFrameDuration) { props.frameDuration = CMTime(value: 1, timescale: 30) }
        return props
    }

    public func setStreamProperties(_ streamProperties: CMIOExtensionStreamProperties) throws {}
    public func authorizedToStartStream(for client: CMIOExtensionClient) -> Bool { true }
    public func startStream() throws { streamingClients += 1 }
    public func stopStream() throws { streamingClients = max(0, streamingClients - 1) }

    public func forwardSampleBuffer(_ sampleBuffer: CMSampleBuffer) {
        guard streamingClients > 0 else { return }
        let hostTime = UInt64(CMClockGetTime(CMClockGetHostTimeClock()).seconds * Double(NSEC_PER_SEC))
        stream.send(sampleBuffer, discontinuity: [], hostTimeInNanoseconds: hostTime)
    }
}

public final class LiveSwapCameraSinkStreamSource: NSObject, CMIOExtensionStreamSource {
    public private(set) var stream: CMIOExtensionStream!
    private let supportedFormat: CMIOExtensionStreamFormat
    private weak var targetSource: LiveSwapCameraSourceStreamSource?

    public init(localizedName: String, direction: CMIOExtensionStream.Direction, targetSource: LiveSwapCameraSourceStreamSource) {
        self.targetSource = targetSource
        var formatDesc: CMFormatDescription?
        CMVideoFormatDescriptionCreate(
            allocator: kCFAllocatorDefault,
            codecType: kCVPixelFormatType_32BGRA,
            width: 1280,
            height: 720,
            extensions: nil,
            formatDescriptionOut: &formatDesc
        )
        self.supportedFormat = CMIOExtensionStreamFormat(
            formatDescription: formatDesc!,
            maxFrameDuration: CMTime(value: 1, timescale: 30),
            minFrameDuration: CMTime(value: 1, timescale: 30),
            validFrameDurations: nil
        )
        super.init()
        let streamID = UUID(uuidString: "A4B12F10-1234-4D1A-8E11-223344556602")!
        self.stream = CMIOExtensionStream(localizedName: localizedName, streamID: streamID, direction: direction, clockType: .hostTime, source: self)
    }

    public var formats: [CMIOExtensionStreamFormat] { [supportedFormat] }
    public var availableProperties: Set<CMIOExtensionProperty> { [.streamActiveFormatIndex] }
    public func streamProperties(forProperties properties: Set<CMIOExtensionProperty>) throws -> CMIOExtensionStreamProperties {
        let props = CMIOExtensionStreamProperties(dictionary: [:])
        if properties.contains(.streamActiveFormatIndex) { props.activeFormatIndex = 0 }
        return props
    }
    public func setStreamProperties(_ streamProperties: CMIOExtensionStreamProperties) throws {}
    public func authorizedToStartStream(for client: CMIOExtensionClient) -> Bool { true }
    public func startStream() throws {}
    public func stopStream() throws {}

    public func consumeSampleBuffer(from client: CMIOExtensionClient, sampleBuffer: CMSampleBuffer) {
        targetSource?.forwardSampleBuffer(sampleBuffer)
    }
}
