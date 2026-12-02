import AppKit
import Foundation

public struct OBSBridgeStatus: Equatable, Sendable {
    public let obsInstalled: Bool
    public let obsVirtualCamExtensionPresent: Bool
    public let syphonPluginPresent: Bool
    public let streamURLString: String

    public var summaryText: String {
        if obsInstalled && obsVirtualCamExtensionPresent {
            return L("vcam.obs.ready")
        }
        if obsInstalled {
            return L("vcam.obs.installed")
        }
        return L("vcam.obs.missing")
    }
}

/// OBS Studio ve Apple-imzalı `com.obsproject.obs-studio.mac-camera-extension` köprüsünü yönetir.
public enum OBSVirtualCameraBridge {
    public static let obsAppPath = "/Applications/OBS.app"
    public static let obsVirtualCamExtPath = "/Applications/OBS.app/Contents/PlugIns/com.obsproject.obs-studio.mac-camera-extension.systemextension"
    public static let obsSyphonPluginPath = "/Applications/OBS.app/Contents/PlugIns/mac-syphon.plugin"

    public static func detectStatus(streamURL: URL) -> OBSBridgeStatus {
        let fm = FileManager.default
        return OBSBridgeStatus(
            obsInstalled: fm.fileExists(atPath: obsAppPath),
            obsVirtualCamExtensionPresent: fm.fileExists(atPath: obsVirtualCamExtPath),
            syphonPluginPresent: fm.fileExists(atPath: obsSyphonPluginPath),
            streamURLString: streamURL.absoluteString
        )
    }

    @MainActor
    public static func copyStreamURLAndShowGuide(streamURL: URL) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(streamURL.absoluteString, forType: .string)

        let status = detectStatus(streamURL: streamURL)
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = L("vcam.obs.alert.title")
        alert.informativeText = Lf("vcam.obs.alert.body", streamURL.absoluteString, status.summaryText)
        if status.obsInstalled {
            alert.addButton(withTitle: L("vcam.obs.open_studio"))
            alert.addButton(withTitle: L("common.ok"))
            if alert.runModal() == .alertFirstButtonReturn {
                NSWorkspace.shared.open(URL(fileURLWithPath: obsAppPath))
            }
        } else {
            alert.addButton(withTitle: L("common.ok"))
            alert.runModal()
        }
    }
}
