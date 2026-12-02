import AppKit
import Foundation

/// Bağımsız LiveSwap Studio karanlık mod + glassmorphism ana penceresi.
@MainActor
public final class LiveSwapMainWindow: NSWindow {
    public let workspaceView: LiveCameraWorkspaceView
    private var languageObserver: NSObjectProtocol?

    public init(autoBootBackend: Bool = true) {
        let initialSize = NSSize(width: 1320, height: 840)
        self.workspaceView = LiveCameraWorkspaceView(autoBootBackend: autoBootBackend)
        super.init(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        title = L("liveswap.window.title")
        minSize = NSSize(width: 1140, height: 720)
        appearance = NSAppearance(named: .darkAqua)
        titlebarAppearsTransparent = true
        backgroundColor = NSColor(srgbRed: 0.06, green: 0.07, blue: 0.10, alpha: 1.0)
        isReleasedWhenClosed = false

        let root = NSView(frame: NSRect(origin: .zero, size: initialSize))
        root.translatesAutoresizingMaskIntoConstraints = true
        root.autoresizingMask = [.width, .height]
        contentView = root

        workspaceView.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(workspaceView)
        NSLayoutConstraint.activate([
            workspaceView.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 14),
            workspaceView.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -14),
            workspaceView.topAnchor.constraint(equalTo: root.topAnchor, constant: 12),
            workspaceView.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -14),
        ])

        languageObserver = NotificationCenter.default.addObserver(
            forName: .appLanguageDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.title = L("liveswap.window.title")
            }
        }

        setContentSize(initialSize)
        center()
    }

    deinit {
        if let languageObserver {
            NotificationCenter.default.removeObserver(languageObserver)
        }
    }
}
