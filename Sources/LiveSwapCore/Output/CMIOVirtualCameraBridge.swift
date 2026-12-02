import Foundation
import os

public struct CMIOExtensionStatus: Equatable, Sendable {
    public let bundled: Bool
    public let hasDeveloperTeamID: Bool
    public let message: String
}

/// İmzalanmış Apple Developer ID mevcut olduğunda yerleşik `CMIOExtension` sanal kamera uzantısını denetler.
public enum CMIOVirtualCameraBridge {
    private static let logger = Logger(subsystem: "com.enginozguz.liveswap.studio", category: "CMIOBridge")
    public static let extensionBundleIdentifier = "com.enginozguz.liveswap.studio.camera-extension"

    public static func inspectStatus() -> CMIOExtensionStatus {
        let sysExtURL = Bundle.main.bundleURL
            .appendingPathComponent("Contents/Library/SystemExtensions", isDirectory: true)
            .appendingPathComponent("\(extensionBundleIdentifier).systemextension", isDirectory: true)
        let bundled = FileManager.default.fileExists(atPath: sysExtURL.path)

        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/security")
        proc.arguments = ["find-identity", "-v", "-p", "codesigning"]
        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = pipe
        var hasTeam = false
        if (try? proc.run()) != nil {
            proc.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""
            hasTeam = output.contains("Apple Development") || output.contains("Developer ID Application")
        }

        if bundled && hasTeam {
            logger.info("Native CMIOExtension ve geliştirici sertifikası bulundu.")
            return CMIOExtensionStatus(
                bundled: true,
                hasDeveloperTeamID: true,
                message: "Yerleşik CMIOExtension uzantısı imzalı ve etkinleştirilmeye hazır."
            )
        }
        return CMIOExtensionStatus(
            bundled: bundled,
            hasDeveloperTeamID: hasTeam,
            message: "Ücretsiz yerel imzalama aktif: Zoom/Meet/Discord için OBS Sanal Kamera Köprüsü kullanılıyor (Apple Developer ID eklendiğinde CMIOExtension doğrudan etkinleşir)."
        )
    }
}
