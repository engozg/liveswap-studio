import AppKit
import Foundation

public struct OBSBridgeStatus: Equatable, Sendable {
    public let obsInstalled: Bool
    public let obsVirtualCamExtensionPresent: Bool
    public let syphonPluginPresent: Bool
    public let streamURLString: String

    public var summaryText: String {
        if obsInstalled && obsVirtualCamExtensionPresent {
            return "OBS ve Apple İmzalı Sanal Kamera Hazır"
        }
        if obsInstalled {
            return "OBS Kurulu (Pencere veya MJPEG Akışı ile Bağlan)"
        }
        return "OBS Bulunamadı (Temiz Çıkış Penceresi Kullanılabilir)"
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
        alert.messageText = "OBS Sanal Kamera Bağlantısı (Zoom / Meet / Discord)"
        alert.informativeText = """
        Yerel sanal kamera akış adresi panoya kopyalandı:
        \(streamURL.absoluteString)

        Durum: \(status.summaryText)

        Bağlantı Adımları (2 yöntemden birini seçin):
        1. Medya / Tarayıcı Kaynağı (En Temiz): OBS'de 'Tarayıcı (Browser)' veya 'Ortam Kaynağı (Media Source)' ekleyin ve panodaki URL'yi yapıştırın.
        2. Pencere Yakalama: 'Temiz Çıkış Penceresi Aç' butonuna tıklayın ve OBS'de 'macOS Screen Capture -> Pencere Yakalama' ile 'LiveSwap Studio — Sanal Kamera Çıkışı' penceresini seçin.

        Ardından OBS sağ alt köşedeki 'Sanal Kamerayı Başlat (Start Virtual Camera)' düğmesine basın; Zoom/Meet/Discord'da kamera olarak 'OBS Virtual Camera' seçin.
        """
        if status.obsInstalled {
            alert.addButton(withTitle: "OBS Studio'yu Aç")
            alert.addButton(withTitle: "Tamam")
            if alert.runModal() == .alertFirstButtonReturn {
                NSWorkspace.shared.open(URL(fileURLWithPath: obsAppPath))
            }
        } else {
            alert.addButton(withTitle: "Tamam")
            alert.runModal()
        }
    }
}
