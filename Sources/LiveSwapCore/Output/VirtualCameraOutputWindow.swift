import AppKit
import CoreGraphics
import Foundation

/// OBS Pencere Yakalama veya harici ekran çıkışı için buton/overlay içermeyen temiz 16:9 sanal çıkış penceresi.
@MainActor
public final class VirtualCameraOutputWindow: NSWindow {
    private let videoLayer = CALayer()
    private let hintLabel = NSTextField(labelWithString: L("vcam.window.hint"))
    private var languageObserver: NSObjectProtocol?

    public init() {
        let size = NSSize(width: 960, height: 540)
        super.init(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        title = L("vcam.window.title")
        appearance = NSAppearance(named: .darkAqua)
        backgroundColor = .black
        isReleasedWhenClosed = false
        contentAspectRatio = NSSize(width: 16, height: 9)
        minSize = NSSize(width: 480, height: 270)

        let host = NSView(frame: NSRect(origin: .zero, size: size))
        host.wantsLayer = true
        host.layer?.backgroundColor = NSColor.black.cgColor
        contentView = host

        videoLayer.contentsGravity = .resizeAspect
        videoLayer.backgroundColor = NSColor.black.cgColor
        videoLayer.frame = host.bounds
        videoLayer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        host.layer?.addSublayer(videoLayer)

        hintLabel.font = .systemFont(ofSize: 13, weight: .medium)
        hintLabel.textColor = .secondaryLabelColor
        hintLabel.alignment = .center
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        host.addSubview(hintLabel)
        NSLayoutConstraint.activate([
            hintLabel.centerXAnchor.constraint(equalTo: host.centerXAnchor),
            hintLabel.centerYAnchor.constraint(equalTo: host.centerYAnchor)
        ])

        languageObserver = NotificationCenter.default.addObserver(
            forName: .appLanguageDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.title = L("vcam.window.title")
                self?.hintLabel.stringValue = L("vcam.window.hint")
            }
        }

        center()
    }

    deinit {
        if let languageObserver {
            NotificationCenter.default.removeObserver(languageObserver)
        }
    }

    public func updateFrame(_ cgImage: CGImage) {
        if !hintLabel.isHidden {
            hintLabel.isHidden = true
        }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        videoLayer.contents = cgImage
        CATransaction.commit()
    }
}
