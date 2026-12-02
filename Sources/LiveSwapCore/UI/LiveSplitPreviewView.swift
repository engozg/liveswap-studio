import AppKit
import CoreGraphics
import Foundation

/// Gerçek zamanlı Önce / Sonra bölünmüş ekran, tek ekran AI / Ham görünümü ve canlı telemetri rozetleri.
@MainActor
public final class LiveSplitPreviewView: NSView {
    public var beforeImage: NSImage? {
        didSet { needsDisplay = true }
    }

    public var afterImage: NSImage? {
        didSet { needsDisplay = true }
    }

    public var viewMode: LiveViewMode = .aiOnly {
        didSet { needsDisplay = true }
    }

    public var hudFPS: Double = 0.0 {
        didSet { needsDisplay = true }
    }

    public var hudLatencyMs: Double = 0.0 {
        didSet { needsDisplay = true }
    }

    public var hudSwappedFaces: Int = 0 {
        didSet { needsDisplay = true }
    }

    public var hudResolutionText: String = "—" {
        didSet { needsDisplay = true }
    }

    public var isRecordingHUD: Bool = false {
        didSet { needsDisplay = true }
    }

    public private(set) var splitRatio: CGFloat = 0.50 {
        didSet {
            let clamped = min(0.98, max(0.02, splitRatio))
            if splitRatio != clamped {
                splitRatio = clamped
            }
            needsDisplay = true
        }
    }

    private var isDraggingDivider = false
    private var languageObserver: NSObjectProtocol?

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 12
        layer?.masksToBounds = true
        layer?.backgroundColor = NSColor(srgbRed: 0.04, green: 0.05, blue: 0.08, alpha: 1.0).cgColor
        layer?.borderWidth = 1.0
        layer?.borderColor = NSColor.white.withAlphaComponent(0.14).cgColor
        languageObserver = NotificationCenter.default.addObserver(
            forName: .appLanguageDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.needsDisplay = true
            }
        }
    }

    deinit {
        if let languageObserver {
            NotificationCenter.default.removeObserver(languageObserver)
        }
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) kullanılmaz")
    }

    public override var isFlipped: Bool { true }

    public func setSplitRatio(_ ratio: CGFloat) {
        splitRatio = ratio
    }

    public func updateImages(rawCG: CGImage?, aiCG: CGImage?) {
        if let rawCG {
            self.beforeImage = NSImage(cgImage: rawCG, size: NSSize(width: rawCG.width, height: rawCG.height))
        }
        if let aiCG {
            self.afterImage = NSImage(cgImage: aiCG, size: NSSize(width: aiCG.width, height: aiCG.height))
        }
    }

    public override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        let targetImg: NSImage?
        switch viewMode {
        case .aiOnly:
            targetImg = afterImage ?? beforeImage
        case .rawOnly:
            targetImg = beforeImage ?? afterImage
        case .split:
            targetImg = afterImage ?? beforeImage
        }

        guard let targetImg else {
            drawEmptyPlaceholder()
            drawTopHUD(in: bounds)
            return
        }

        let drawRect = aspectFitRect(imageSize: targetImg.size, container: bounds.insetBy(dx: 8, dy: 8))

        switch viewMode {
        case .aiOnly:
            targetImg.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0, respectFlipped: true, hints: nil)
            drawCornerTag(afterImage != nil ? L("live.preview.tag.live_ai") : L("live.preview.tag.camera"), at: CGPoint(x: drawRect.minX + 12, y: drawRect.minY + 12))

        case .rawOnly:
            (beforeImage ?? targetImg).draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0, respectFlipped: true, hints: nil)
            drawCornerTag(L("live.preview.tag.raw_camera"), at: CGPoint(x: drawRect.minX + 12, y: drawRect.minY + 12))

        case .split:
            if let before = beforeImage, let after = afterImage {
                let splitX = drawRect.minX + drawRect.width * splitRatio

                NSGraphicsContext.saveGraphicsState()
                NSBezierPath(rect: CGRect(x: bounds.minX, y: bounds.minY, width: splitX - bounds.minX, height: bounds.height)).addClip()
                before.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0, respectFlipped: true, hints: nil)
                NSGraphicsContext.restoreGraphicsState()

                NSGraphicsContext.saveGraphicsState()
                NSBezierPath(rect: CGRect(x: splitX, y: bounds.minY, width: bounds.maxX - splitX, height: bounds.height)).addClip()
                after.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0, respectFlipped: true, hints: nil)
                NSGraphicsContext.restoreGraphicsState()

                NSColor(srgbRed: 0.30, green: 0.85, blue: 1.0, alpha: 0.92).setStroke()
                let line = NSBezierPath()
                line.lineWidth = 2.0
                line.move(to: CGPoint(x: splitX, y: drawRect.minY))
                line.line(to: CGPoint(x: splitX, y: drawRect.maxY))
                line.stroke()

                let knobRect = CGRect(x: splitX - 13, y: drawRect.midY - 13, width: 26, height: 26)
                NSColor.controlAccentColor.setFill()
                NSBezierPath(ovalIn: knobRect).fill()
                NSColor.white.setStroke()
                let ring = NSBezierPath(ovalIn: knobRect)
                ring.lineWidth = 2.0
                ring.stroke()

                drawCornerTag(L("live.preview.tag.before"), at: CGPoint(x: drawRect.minX + 12, y: drawRect.minY + 12))
                drawCornerTag(L("live.preview.tag.after_ai"), at: CGPoint(x: drawRect.maxX - 96, y: drawRect.minY + 12))
            } else {
                targetImg.draw(in: drawRect, from: .zero, operation: .sourceOver, fraction: 1.0, respectFlipped: true, hints: nil)
                drawCornerTag(L("live.preview.tag.live_camera"), at: CGPoint(x: drawRect.minX + 12, y: drawRect.minY + 12))
            }
        }

        drawTopHUD(in: drawRect)
    }

    private func drawEmptyPlaceholder() {
        let msg = L("live.preview.empty") as NSString
        let para = NSMutableParagraphStyle()
        para.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13.5, weight: .medium),
            .foregroundColor: NSColor.secondaryLabelColor,
            .paragraphStyle: para,
        ]
        let sz = msg.size(withAttributes: attrs)
        msg.draw(
            in: CGRect(x: bounds.midX - sz.width / 2, y: bounds.midY - sz.height / 2, width: sz.width + 8, height: sz.height + 8),
            withAttributes: attrs
        )
    }

    private func drawTopHUD(in drawRect: CGRect) {
        let latencyText = hudLatencyMs > 0 ? String(format: "%.0f ms", hudLatencyMs) : "—"
        let fpsText = hudFPS > 0 ? String(format: "%.1f FPS", hudFPS) : "— FPS"
        let facesText = Lf("live.preview.hud.faces", hudSwappedFaces)
        let status = "\(fpsText) • \(latencyText) • \(facesText) • \(hudResolutionText)"
        let y = max(12, drawRect.maxY - 34)
        drawCornerTag(status, at: CGPoint(x: max(12, drawRect.minX + 12), y: y))

        if isRecordingHUD {
            drawCornerTag(
                L("live.preview.tag.recording"),
                at: CGPoint(x: max(12, drawRect.maxX - 104), y: y),
                fill: NSColor.systemRed.withAlphaComponent(0.86)
            )
        }
    }

    private func drawCornerTag(
        _ title: String,
        at origin: CGPoint,
        fill: NSColor = NSColor.black.withAlphaComponent(0.68)
    ) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 10.5, weight: .bold),
            .foregroundColor: NSColor.white,
        ]
        let sz = (title as NSString).size(withAttributes: attrs)
        let boxWidth = max(62, ceil(sz.width) + 18)
        let rect = CGRect(origin: origin, size: CGSize(width: boxWidth, height: 22))
        fill.setFill()
        NSBezierPath(roundedRect: rect, xRadius: 6, yRadius: 6).fill()
        (title as NSString).draw(
            in: CGRect(x: rect.minX + 9, y: rect.minY + 4, width: boxWidth - 18, height: 15),
            withAttributes: attrs
        )
    }

    public override func mouseDown(with event: NSEvent) {
        guard viewMode == .split, beforeImage != nil, afterImage != nil else { return }
        isDraggingDivider = true
        updateSplitFromMouse(event)
    }

    public override func mouseDragged(with event: NSEvent) {
        if isDraggingDivider {
            updateSplitFromMouse(event)
        }
    }

    public override func mouseUp(with event: NSEvent) {
        isDraggingDivider = false
    }

    private func updateSplitFromMouse(_ event: NSEvent) {
        guard let target = afterImage ?? beforeImage else { return }
        let drawRect = aspectFitRect(imageSize: target.size, container: bounds.insetBy(dx: 8, dy: 8))
        guard drawRect.width > 10 else { return }
        let pt = convert(event.locationInWindow, from: nil)
        splitRatio = (pt.x - drawRect.minX) / drawRect.width
    }

    private func aspectFitRect(imageSize: NSSize, container: NSRect) -> NSRect {
        guard imageSize.width > 0, imageSize.height > 0, container.width > 0, container.height > 0 else {
            return container
        }
        let scale = min(container.width / imageSize.width, container.height / imageSize.height)
        let w = imageSize.width * scale
        let h = imageSize.height * scale
        return NSRect(
            x: container.midX - w / 2,
            y: container.midY - h / 2,
            width: w,
            height: h
        )
    }
}
