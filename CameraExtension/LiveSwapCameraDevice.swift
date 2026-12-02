import CoreMediaIO
import Foundation

public final class LiveSwapCameraDeviceSource: NSObject, CMIOExtensionDeviceSource {
    public private(set) var device: CMIOExtensionDevice!
    public let sourceStream: LiveSwapCameraSourceStreamSource
    public let sinkStream: LiveSwapCameraSinkStreamSource

    public init(localizedName: String) {
        let deviceID = UUID(uuidString: "9E4A281D-8E3B-4A7C-9F60-1C2D3E4F5A6B")!
        self.sourceStream = LiveSwapCameraSourceStreamSource(localizedName: "LiveSwap Çıkış", direction: .source)
        self.sinkStream = LiveSwapCameraSinkStreamSource(localizedName: "LiveSwap Giriş", direction: .sink, targetSource: sourceStream)
        super.init()
        self.device = CMIOExtensionDevice(localizedName: localizedName, deviceID: deviceID, legacyDeviceID: nil, source: self)
        try? self.device.addStream(sourceStream.stream)
        try? self.device.addStream(sinkStream.stream)
    }

    public var availableProperties: Set<CMIOExtensionProperty> {
        [.deviceTransportType, .deviceModel]
    }

    public func deviceProperties(forProperties properties: Set<CMIOExtensionProperty>) throws -> CMIOExtensionDeviceProperties {
        let props = CMIOExtensionDeviceProperties(dictionary: [:])
        if properties.contains(.deviceTransportType) {
            props.transportType = Int(kIOAudioDeviceTransportTypeVirtual)
        }
        if properties.contains(.deviceModel) {
            props.model = "LiveSwap Studio Virtual Camera v1.0"
        }
        return props
    }

    public func setDeviceProperties(_ deviceProperties: CMIOExtensionDeviceProperties) throws {}
}
