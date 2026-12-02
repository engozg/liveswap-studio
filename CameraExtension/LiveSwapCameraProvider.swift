import CoreMediaIO
import Foundation

public final class LiveSwapCameraProviderSource: NSObject, CMIOExtensionProviderSource {
    public private(set) var provider: CMIOExtensionProvider?
    private var deviceSource: LiveSwapCameraDeviceSource?

    public override init() {
        super.init()
        let provider = CMIOExtensionProvider(source: self, clientQueue: nil)
        self.provider = provider
        let device = LiveSwapCameraDeviceSource(localizedName: "LiveSwap Studio Kamera")
        self.deviceSource = device
        try? provider.addDevice(device.device)
    }

    public func connect(to client: CMIOExtensionClient) throws {}
    public func disconnect(from client: CMIOExtensionClient) {}

    public var availableProperties: Set<CMIOExtensionProperty> {
        [.providerManufacturer]
    }

    public func providerProperties(forProperties properties: Set<CMIOExtensionProperty>) throws -> CMIOExtensionProviderProperties {
        let props = CMIOExtensionProviderProperties(dictionary: [:])
        if properties.contains(.providerManufacturer) {
            props.manufacturer = "LiveSwap Studio"
        }
        return props
    }

    public func setProviderProperties(_ providerProperties: CMIOExtensionProviderProperties) throws {}
}
