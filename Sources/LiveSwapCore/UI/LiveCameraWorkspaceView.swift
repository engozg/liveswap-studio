import AppKit
import AVFoundation
import CoreMedia
import Foundation
import UniformTypeIdentifiers

private final class FlippedDocumentView: NSView {
    override var isFlipped: Bool { true }
}

/// LiveSwap Studio ve FaceForge Studio "Canlı Kamera" sekmesinin ortak Dark Mode + Glassmorphism çalışma alanı.
@MainActor
public final class LiveCameraWorkspaceView: NSView {
    private let client = LiveEngineClient.shared
    private let cameraManager = CameraCaptureManager()
    private let recorder = LiveMultiTrackRecorder()

    private var config = LiveSessionConfigDTO()
    private var cameras: [LiveCameraDeviceInfo] = []
    private var microphones: [LiveAudioDeviceInfo] = []
    private var references: [ReferenceFaceItemDTO] = []
    private var restylePresets: [RestylePresetDTO] = []
    private var selectedReferenceID: String?
    private var activeSourcePaths: [String] = []
    private var virtualOutputWindow: VirtualCameraOutputWindow?

    private var latestRawCGImage: CGImage?
    private var latestAICGImage: CGImage?
    private var latestPTS: CMTime = .zero
    private var isCameraRunning = false
    private var isRecording = false
    private var configSyncTask: Task<Void, Never>?
    private var showLanguagePicker: Bool
    private let languageController = CompactLanguagePopupController()
    private var localizationUpdaters: [@MainActor () -> Void] = []
    private var languageObserver: NSObjectProtocol?
    private var lastDynamicStatusKind: LiveStatusKind = .ready

    private enum LiveStatusKind {
        case ready
        case connecting
        case readyActive(String)
        case readyPort(Int)
        case cameraStopped
        case cameraDenied
        case noRefWarning
    }

    // Test doğrulama erişimcileri
    private var leftPaneView = NSView()
    private var centerPaneView = NSView()
    private var rightPaneView = NSView()
    public var leftPaneFrameForTesting: NSRect { leftPaneView.frame }
    public var centerPaneFrameForTesting: NSRect { centerPaneView.frame }
    public var rightPaneFrameForTesting: NSRect { rightPaneView.frame }
    public var virtualOutputWindowForTesting: VirtualCameraOutputWindow? { virtualOutputWindow }
    public var isFaceSwapEnabledForTesting: Bool { config.face_swap_enabled }
    public var isCameraRunningForTesting: Bool { isCameraRunning }
    public var cameraButtonTitleForTesting: String { cameraBtn.title }
    public var swapButtonTitleForTesting: String { swapToggleBtn.title }

    public func openVirtualOutputWindowForTesting() {
        openCleanOutputWindowClicked()
    }

    // MARK: - Üst ve Orta Kontroller
    private let cameraBtn = NSButton(title: L("live.btn.start_camera"), target: nil, action: nil)
    private let swapToggleBtn = NSButton(title: L("live.btn.swap_on"), target: nil, action: nil)
    private lazy var viewModeSegment = NSSegmentedControl(
        labels: [L("live.seg.ai"), L("live.seg.split"), L("live.seg.raw")],
        trackingMode: .selectOne,
        target: self,
        action: #selector(viewModeSegmentChanged)
    )
    private let mirrorBtn = NSButton(title: L("live.btn.mirror_off"), target: nil, action: nil)
    private let recordBtn = NSButton(title: L("live.btn.record_start"), target: nil, action: nil)
    private let snapshotBtn = NSButton(title: L("live.btn.snapshot"), target: nil, action: nil)
    private let cleanWindowBtn = NSButton(title: L("live.btn.clean_window"), target: nil, action: nil)
    private let obsGuideBtn = NSButton(title: L("live.btn.obs_cam"), target: nil, action: nil)

    private let previewView = LiveSplitPreviewView(frame: .zero)
    private let liveStatusLabel = NSTextField(labelWithString: L("live.status.ready"))

    // MARK: - Sol Sütun Kontrolleri
    private let cameraPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let micPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let resolutionPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let refCountLabel = NSTextField(labelWithString: Lf("live.lbl.ref_count", 0))
    private let refsStack = NSStackView()
    private let recordingsStack = NSStackView()

    // MARK: - Sağ Sütun Kontrolleri
    private let perfPresetPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let swapperPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let detectorPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let pixelBoostPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let identitySlider = NSSlider(value: 0.55, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)
    private let landmarker68Switch = NSSwitch()
    private let swapAllFacesSwitch = NSSwitch()

    private let bisenetSwitch = NSSwitch()
    private let bisenetPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let xsegPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let glassesSwitch = NSSwitch()
    private let eyesSwitch = NSSwitch()
    private let mouthSwitch = NSSwitch()
    private let labSwitch = NSSwitch()
    private let labStrengthSlider = NSSlider(value: 0.35, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)
    private let poissonBlendSwitch = NSSwitch()
    private let sharpenSlider = NSSlider(value: 0.15, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)
    private let temporalSwitch = NSSwitch()
    private let restorerPopup = NSPopUpButton(frame: .zero, pullsDown: false)

    private let restylePopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let restyleIntensitySlider = NSSlider(value: 0.75, minValue: 0.0, maxValue: 1.0, target: nil, action: nil)

    private let trackModePopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let codecPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let recordAudioSwitch = NSSwitch()
    private let obsStatusLabel = NSTextField(labelWithString: L("live.status.checking_obs"))

    private var swapperItems: [(String, String)] {
        [
            ("simswap_512", L("live.opt.swapper.simswap_512")),
            ("inswapper_128", L("live.opt.swapper.inswapper_128")),
            ("ghost_1_256", L("live.opt.swapper.ghost_1_256")),
            ("hyperswap_1a_256", L("live.opt.swapper.hyperswap_1a_256")),
            ("hyperswap_1b_256", L("live.opt.swapper.hyperswap_1b_256")),
            ("hyperswap_1c_256", L("live.opt.swapper.hyperswap_1c_256")),
            ("alphaface_256", L("live.opt.swapper.alphaface_256")),
            ("uniface_256", L("live.opt.swapper.uniface_256"))
        ]
    }

    private var detectorItems: [(String, String)] {
        [
            ("yunet", L("live.opt.detector.yunet")),
            ("buffalo_l", L("live.opt.detector.buffalo_l"))
        ]
    }

    private var pixelBoostItems: [(String, String)] {
        [
            ("1x", L("live.opt.boost.1x")),
            ("512x512", L("live.opt.boost.512x512"))
        ]
    }

    private var bisenetItems: [(String, String)] {
        [
            ("bisenet_18", L("live.opt.bisenet.18")),
            ("bisenet_34", L("live.opt.bisenet.34"))
        ]
    }

    private var xsegItems: [(String, String)] {
        [
            ("none", L("live.opt.xseg.none")),
            ("xseg_1", L("live.opt.xseg.1"))
        ]
    }

    private var restorerItems: [(String, String)] {
        [
            ("none", L("live.opt.restorer.none")),
            ("gfpgan_1.4", L("live.opt.restorer.gfpgan")),
            ("gpen_bfr_512", L("live.opt.restorer.gpen512"))
        ]
    }

    private var defaultRestyleFallback: [(String, String)] {
        [
            ("none", L("live.opt.restyle.none")),
            ("cinematic", L("live.opt.restyle.cinematic")),
            ("anime", L("live.opt.restyle.anime")),
            ("cyberpunk", L("live.opt.restyle.cyberpunk")),
            ("noir", L("live.opt.restyle.noir")),
            ("oil_paint", L("live.opt.restyle.oil_paint")),
            ("studio_portrait", L("live.opt.restyle.studio_portrait")),
            ("vintage_35mm", L("live.opt.restyle.vintage_35mm")),
            ("sketch", L("live.opt.restyle.sketch"))
        ]
    }

    public init(autoBootBackend: Bool = true, showLanguagePicker: Bool = true) {
        self.showLanguagePicker = showLanguagePicker
        super.init(frame: NSRect(x: 0, y: 0, width: 1240, height: 740))
        wantsLayer = true
        registerForDraggedTypes([.fileURL])

        buildLayout()
        wireCallbacks()
        refreshDevices()
        refreshRecordingsList()
        refreshOBSAndCMIOStatus()
        applyLocalization()

        languageObserver = NotificationCenter.default.addObserver(
            forName: .appLanguageDidChange,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.applyLocalization()
            }
        }

        if autoBootBackend {
            bootAndLoadRemoteData()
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

    // MARK: - Sürükle & Bırak (Referans Yüz)
    public override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        if let urls = extractDroppedImageURLs(sender.draggingPasteboard), !urls.isEmpty {
            return .copy
        }
        return []
    }

    public override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard let urls = extractDroppedImageURLs(sender.draggingPasteboard), !urls.isEmpty else {
            return false
        }
        Task { await addReferenceFiles(urls) }
        return true
    }

    private func extractDroppedImageURLs(_ pb: NSPasteboard) -> [URL]? {
        guard let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] else {
            return nil
        }
        let exts = Set(["png", "jpg", "jpeg", "webp", "heic", "heif", "bmp"])
        return urls.filter { exts.contains($0.pathExtension.lowercased()) }
    }

    // MARK: - Dış Yaşam Döngüsü
    public func syncWithAlreadyRunningBackend() {
        bootAndLoadRemoteData()
    }

    public func stopActiveSession() {
        cameraManager.stop()
        client.disconnectStream()
        isCameraRunning = false
        cameraBtn.title = L("live.btn.start_camera")
        if isRecording {
            Task {
                _ = await recorder.stopRecording()
                await MainActor.run {
                    self.isRecording = false
                    self.previewView.isRecordingHUD = false
                    self.recordBtn.title = L("live.btn.record_start")
                    self.refreshRecordingsList()
                }
            }
        }
    }

    // MARK: - Yerleşim
    private func buildLayout() {
        let left = buildLeftColumn()
        let center = buildCenterColumn()
        let right = buildRightColumn()

        leftPaneView = left
        centerPaneView = center
        rightPaneView = right

        left.translatesAutoresizingMaskIntoConstraints = false
        center.translatesAutoresizingMaskIntoConstraints = false
        right.translatesAutoresizingMaskIntoConstraints = false

        addSubview(left)
        addSubview(center)
        addSubview(right)

        NSLayoutConstraint.activate([
            left.leadingAnchor.constraint(equalTo: leadingAnchor),
            left.topAnchor.constraint(equalTo: topAnchor),
            left.bottomAnchor.constraint(equalTo: bottomAnchor),
            left.widthAnchor.constraint(equalToConstant: 280),

            right.trailingAnchor.constraint(equalTo: trailingAnchor),
            right.topAnchor.constraint(equalTo: topAnchor),
            right.bottomAnchor.constraint(equalTo: bottomAnchor),
            right.widthAnchor.constraint(equalToConstant: 330),

            center.leadingAnchor.constraint(equalTo: left.trailingAnchor, constant: 12),
            center.trailingAnchor.constraint(equalTo: right.leadingAnchor, constant: -12),
            center.topAnchor.constraint(equalTo: topAnchor),
            center.bottomAnchor.constraint(equalTo: bottomAnchor),
            center.widthAnchor.constraint(greaterThanOrEqualToConstant: 420),
        ])
    }

    private func buildLeftColumn() -> NSView {
        let panel = makeGlassPanel()

        let refreshDevBtn = makeActionButtonKey("live.btn.refresh_devices", symbol: "arrow.clockwise", action: #selector(refreshDevicesClicked))
        let addRefBtn = makeActionButtonKey("live.btn.add_ref", symbol: "person.crop.circle.badge.plus", action: #selector(addReferenceClicked))

        refCountLabel.font = .systemFont(ofSize: 11.5, weight: .semibold)
        refCountLabel.textColor = .controlAccentColor

        refsStack.orientation = .vertical
        refsStack.alignment = .width
        refsStack.spacing = 6

        let refScroll = makeScrollContainer(stack: refsStack)
        setRefsPlaceholder(L("live.lbl.ref_empty"))

        recordingsStack.orientation = .vertical
        recordingsStack.alignment = .width
        recordingsStack.spacing = 5
        let recScroll = makeScrollContainer(stack: recordingsStack)

        let topStack = NSStackView(views: [
            makeSectionHeaderKey("live.sec.camera_audio", symbol: "video.fill"),
            labeledRowKey("live.lbl.camera", cameraPopup),
            labeledRowKey("live.lbl.microphone", micPopup),
            labeledRowKey("live.lbl.resolution", resolutionPopup),
            refreshDevBtn,
            makeSeparator(),
            makeSectionHeaderKey("live.sec.ref_library", symbol: "person.2.crop.square.stack"),
            addRefBtn,
            refCountLabel,
        ])
        topStack.orientation = .vertical
        topStack.alignment = .width
        topStack.spacing = 7
        topStack.translatesAutoresizingMaskIntoConstraints = false

        let recHeader = makeSectionHeaderKey("live.sec.recordings", symbol: "folder.fill")
        recHeader.translatesAutoresizingMaskIntoConstraints = false

        panel.addSubview(topStack)
        panel.addSubview(refScroll)
        panel.addSubview(recHeader)
        panel.addSubview(recScroll)

        NSLayoutConstraint.activate([
            topStack.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            topStack.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            topStack.topAnchor.constraint(equalTo: panel.topAnchor, constant: 12),

            refScroll.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            refScroll.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            refScroll.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 8),
            refScroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 190),

            recHeader.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            recHeader.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            recHeader.topAnchor.constraint(equalTo: refScroll.bottomAnchor, constant: 10),

            recScroll.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            recScroll.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            recScroll.topAnchor.constraint(equalTo: recHeader.bottomAnchor, constant: 6),
            recScroll.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -12),
            recScroll.heightAnchor.constraint(equalToConstant: 145),
        ])
        return panel
    }

    private func buildCenterColumn() -> NSView {
        let panel = makeGlassPanel()

        previewView.translatesAutoresizingMaskIntoConstraints = false
        previewView.viewMode = .aiOnly

        cameraBtn.bezelStyle = .rounded
        cameraBtn.target = self
        cameraBtn.action = #selector(toggleCameraClicked)

        swapToggleBtn.bezelStyle = .rounded
        swapToggleBtn.target = self
        swapToggleBtn.action = #selector(toggleFaceSwapClicked)

        viewModeSegment.selectedSegment = 0
        viewModeSegment.segmentStyle = .texturedRounded

        mirrorBtn.bezelStyle = .rounded
        mirrorBtn.target = self
        mirrorBtn.action = #selector(toggleMirrorClicked)

        recordBtn.bezelStyle = .rounded
        recordBtn.target = self
        recordBtn.action = #selector(toggleRecordClicked)

        snapshotBtn.bezelStyle = .rounded
        snapshotBtn.target = self
        snapshotBtn.action = #selector(captureSnapshotClicked)

        cleanWindowBtn.bezelStyle = .rounded
        cleanWindowBtn.target = self
        cleanWindowBtn.action = #selector(openCleanOutputWindowClicked)

        obsGuideBtn.bezelStyle = .rounded
        obsGuideBtn.target = self
        obsGuideBtn.action = #selector(openOBSGuideClicked)

        var row1Views: [NSView] = [cameraBtn, swapToggleBtn, viewModeSegment, mirrorBtn]
        let row1Spacer = NSView()
        row1Spacer.setContentHuggingPriority(.init(1), for: .horizontal)
        row1Spacer.setContentCompressionResistancePriority(.init(1), for: .horizontal)
        row1Views.append(row1Spacer)
        if showLanguagePicker {
            row1Views.append(languageController.popup)
        }
        let row1 = NSStackView(views: row1Views)
        row1.orientation = .horizontal
        row1.alignment = .centerY
        row1.spacing = 8
        row1.translatesAutoresizingMaskIntoConstraints = false

        let row2 = NSStackView(views: [recordBtn, snapshotBtn, cleanWindowBtn, obsGuideBtn, NSView()])
        row2.orientation = .horizontal
        row2.alignment = .centerY
        row2.spacing = 8
        row2.translatesAutoresizingMaskIntoConstraints = false

        liveStatusLabel.font = .monospacedDigitSystemFont(ofSize: 11.5, weight: .medium)
        liveStatusLabel.textColor = .secondaryLabelColor
        liveStatusLabel.lineBreakMode = .byTruncatingTail
        liveStatusLabel.translatesAutoresizingMaskIntoConstraints = false

        panel.addSubview(previewView)
        panel.addSubview(row1)
        panel.addSubview(row2)
        panel.addSubview(liveStatusLabel)

        NSLayoutConstraint.activate([
            previewView.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            previewView.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            previewView.topAnchor.constraint(equalTo: panel.topAnchor, constant: 12),
            previewView.heightAnchor.constraint(greaterThanOrEqualToConstant: 360),

            row1.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            row1.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            row1.topAnchor.constraint(equalTo: previewView.bottomAnchor, constant: 10),

            row2.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            row2.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            row2.topAnchor.constraint(equalTo: row1.bottomAnchor, constant: 8),

            liveStatusLabel.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 12),
            liveStatusLabel.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -12),
            liveStatusLabel.topAnchor.constraint(equalTo: row2.bottomAnchor, constant: 8),
            liveStatusLabel.bottomAnchor.constraint(equalTo: panel.bottomAnchor, constant: -12),
        ])
        return panel
    }

    private func buildRightColumn() -> NSView {
        let panel = makeGlassPanel()

        populatePopup(
            perfPresetPopup,
            items: LivePerformancePreset.allCases.map { ($0.rawValue, $0.displayName) }
        )
        perfPresetPopup.selectItem(withTitle: LivePerformancePreset.balanced.displayName)

        populatePopup(swapperPopup, items: swapperItems)
        populatePopup(detectorPopup, items: detectorItems)
        populatePopup(pixelBoostPopup, items: pixelBoostItems)
        populatePopup(bisenetPopup, items: bisenetItems)
        populatePopup(xsegPopup, items: xsegItems)
        populatePopup(restorerPopup, items: restorerItems)
        populatePopup(restylePopup, items: defaultRestyleFallback)
        populatePopup(trackModePopup, items: RecordingTrackMode.allCases.map { ($0.rawValue, $0.displayName) })
        populatePopup(codecPopup, items: LiveVideoCodec.allCases.map { ($0.rawValue, $0.displayName) })

        landmarker68Switch.state = .off
        swapAllFacesSwitch.state = .off
        bisenetSwitch.state = .on
        glassesSwitch.state = .on
        eyesSwitch.state = .off
        mouthSwitch.state = .off
        labSwitch.state = .on
        poissonBlendSwitch.state = .off
        temporalSwitch.state = .on
        recordAudioSwitch.state = .on

        obsStatusLabel.font = .systemFont(ofSize: 11)
        obsStatusLabel.textColor = .secondaryLabelColor
        obsStatusLabel.maximumNumberOfLines = 3
        obsStatusLabel.preferredMaxLayoutWidth = 290

        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        scroll.hasVerticalScroller = true
        scroll.translatesAutoresizingMaskIntoConstraints = false

        let doc = FlippedDocumentView()
        doc.translatesAutoresizingMaskIntoConstraints = false

        let form = NSStackView(views: [
            makeSectionHeaderKey("live.sec.preset", symbol: "gauge.with.dots.needle.67percent"),
            labeledRowKey("live.lbl.preset", perfPresetPopup),
            makeSeparator(),
            makeSectionHeaderKey("live.sec.engine", symbol: "wand.and.stars"),
            labeledRowKey("live.lbl.swapper", swapperPopup),
            labeledRowKey("live.lbl.detector", detectorPopup),
            labeledRowKey("live.lbl.pixel_boost", pixelBoostPopup),
            labeledRowKey("live.lbl.identity", identitySlider),
            switchRowKey("live.sw.landmarker68", landmarker68Switch),
            switchRowKey("live.sw.swap_all", swapAllFacesSwitch),
            makeSeparator(),
            makeSectionHeaderKey("live.sec.mask_color", symbol: "face.dashed"),
            switchRowKey("live.sw.bisenet", bisenetSwitch),
            labeledRowKey("live.lbl.bisenet_model", bisenetPopup),
            labeledRowKey("live.lbl.xseg", xsegPopup),
            switchRowKey("live.sw.glasses", glassesSwitch),
            switchRowKey("live.sw.eyes", eyesSwitch),
            switchRowKey("live.sw.mouth", mouthSwitch),
            switchRowKey("live.sw.lab", labSwitch),
            labeledRowKey("live.lbl.lab_strength", labStrengthSlider),
            switchRowKey("live.sw.poisson", poissonBlendSwitch),
            labeledRowKey("live.lbl.sharpen", sharpenSlider),
            switchRowKey("live.sw.temporal", temporalSwitch),
            labeledRowKey("live.lbl.restorer", restorerPopup),
            makeSeparator(),
            makeSectionHeaderKey("live.sec.restyle", symbol: "paintpalette.fill"),
            labeledRowKey("live.lbl.restyle", restylePopup),
            labeledRowKey("live.lbl.restyle_intensity", restyleIntensitySlider),
            makeSeparator(),
            makeSectionHeaderKey("live.sec.vcam_record", symbol: "record.circle"),
            labeledRowKey("live.lbl.track_mode", trackModePopup),
            labeledRowKey("live.lbl.codec", codecPopup),
            switchRowKey("live.sw.record_audio", recordAudioSwitch),
            obsStatusLabel,
        ])
        form.orientation = .vertical
        form.alignment = .width
        form.spacing = 8
        form.edgeInsets = NSEdgeInsets(top: 12, left: 12, bottom: 16, right: 12)
        form.translatesAutoresizingMaskIntoConstraints = false

        doc.addSubview(form)
        scroll.documentView = doc
        panel.addSubview(scroll)

        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: panel.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: panel.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: panel.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: panel.bottomAnchor),

            form.leadingAnchor.constraint(equalTo: doc.leadingAnchor),
            form.trailingAnchor.constraint(equalTo: doc.trailingAnchor),
            form.topAnchor.constraint(equalTo: doc.topAnchor),
            form.bottomAnchor.constraint(equalTo: doc.bottomAnchor),
            doc.widthAnchor.constraint(equalTo: scroll.contentView.widthAnchor),
        ])

        attachSettingListeners()
        return panel
    }

    // MARK: - Geri Çağrılar ve Canlı Akış
    private func wireCallbacks() {
        cameraManager.onVideoFrame = { [weak self] pixelBuffer, pts, jpegData in
            guard let self else { return }
            let rawCG = self.cameraManager.makeCGImage(from: pixelBuffer)
            let width = UInt32(CVPixelBufferGetWidth(pixelBuffer))
            let height = UInt32(CVPixelBufferGetHeight(pixelBuffer))
            self.client.sendFrameIfReady(jpegData: jpegData, width: width, height: height)

            Task { @MainActor [weak self] in
                guard let self else { return }
                self.latestRawCGImage = rawCG
                self.latestPTS = pts
                if !self.config.face_swap_enabled && self.config.restyle_preset == "none" {
                    self.previewView.updateImages(rawCG: rawCG, aiCG: rawCG)
                    if let rawCG {
                        self.virtualOutputWindow?.updateFrame(rawCG)
                    }
                } else {
                    self.previewView.updateImages(rawCG: rawCG, aiCG: nil)
                }
            }
        }

        cameraManager.onAudioSampleBuffer = { [weak self] sampleBuffer in
            self?.recorder.appendAudio(sampleBuffer)
        }

        cameraManager.onRuntimeError = { [weak self] msg in
            Task { @MainActor [weak self] in
                self?.liveStatusLabel.stringValue = msg
            }
        }

        client.onDecodedFrame = { [weak self] decoded in
            guard let self else { return }
            guard let rep = NSBitmapImageRep(data: decoded.jpegData),
                  let aiCG = rep.cgImage else {
                return
            }
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.latestAICGImage = aiCG
                self.previewView.hudFPS = Double(decoded.fps)
                self.previewView.hudLatencyMs = Double(decoded.elapsedMs)
                self.previewView.hudSwappedFaces = Int(decoded.swappedFaces)
                self.previewView.hudResolutionText = "\(decoded.width)×\(decoded.height)"
                self.previewView.updateImages(rawCG: nil, aiCG: aiCG)
                self.virtualOutputWindow?.updateFrame(aiCG)
                if self.config.face_swap_enabled {
                    let activeName = self.references.first(where: { $0.id == self.selectedReferenceID })?.name ?? L("common.unselected")
                    if self.activeSourcePaths.isEmpty {
                        self.lastDynamicStatusKind = .noRefWarning
                        self.liveStatusLabel.stringValue = L("live.status.no_ref_warning")
                    } else {
                        self.liveStatusLabel.stringValue = Lf(
                            "live.status.streaming_metrics",
                            activeName,
                            Int(decoded.swappedFaces),
                            Double(decoded.fps),
                            Double(decoded.elapsedMs)
                        )
                    }
                }
                if self.isRecording {
                    self.recorder.appendFrames(rawImage: self.latestRawCGImage, aiImage: aiCG, pts: self.latestPTS)
                }
            }
        }

        client.onStreamError = { [weak self] msg in
            Task { @MainActor [weak self] in
                self?.liveStatusLabel.stringValue = msg
            }
        }
    }

    private func attachSettingListeners() {
        perfPresetPopup.target = self
        perfPresetPopup.action = #selector(perfPresetChanged)

        let popups = [swapperPopup, detectorPopup, pixelBoostPopup, bisenetPopup, xsegPopup, restorerPopup, restylePopup]
        for p in popups {
            p.target = self
            p.action = #selector(anySettingChanged)
        }

        let switches = [landmarker68Switch, swapAllFacesSwitch, bisenetSwitch, glassesSwitch, eyesSwitch, mouthSwitch, labSwitch, poissonBlendSwitch, temporalSwitch]
        for s in switches {
            s.target = self
            s.action = #selector(anySettingChanged)
        }

        let sliders = [identitySlider, labStrengthSlider, sharpenSlider, restyleIntensitySlider]
        for sl in sliders {
            sl.target = self
            sl.action = #selector(anySettingChanged)
            sl.isContinuous = false
        }
    }

    private func bootAndLoadRemoteData() {
        lastDynamicStatusKind = .connecting
        liveStatusLabel.stringValue = L("live.status.connecting")
        Task {
            do {
                try await client.ensureBackendRunning()
                let presets = try? await client.fetchPresets()
                let items = (try? await client.listReferences()) ?? []

                await MainActor.run {
                    if let presets, !presets.isEmpty {
                        self.restylePresets = presets
                        self.repopulateKeepingSelection(self.restylePopup, items: self.localizedRestyleItems())
                    }
                    self.references = items
                    if let first = items.first, self.selectedReferenceID == nil {
                        self.selectedReferenceID = first.id
                        self.activeSourcePaths = first.image_paths
                        self.config.source_image_paths = first.image_paths
                    }
                    self.rebuildReferencesList()
                }

                let snapshot = await MainActor.run { self.config }
                let applied = try await client.updateConfig(snapshot)
                await MainActor.run {
                    self.config = applied
                    if let activeName = self.references.first(where: { $0.id == self.selectedReferenceID })?.name {
                        self.lastDynamicStatusKind = .readyActive(activeName)
                        self.liveStatusLabel.stringValue = Lf("live.status.ready_active", activeName)
                    } else {
                        self.lastDynamicStatusKind = .readyPort(self.client.port)
                        self.liveStatusLabel.stringValue = Lf("live.status.ready_port", self.client.port)
                    }
                }
            } catch {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = Lf("live.status.engine_error", error.localizedDescription)
                }
            }
        }
    }

    private func refreshDevices() {
        cameras = CameraCaptureManager.availableCameras()
        microphones = CameraCaptureManager.availableMicrophones()

        let camIdx = max(0, cameraPopup.indexOfSelectedItem)
        cameraPopup.removeAllItems()
        if cameras.isEmpty {
            cameraPopup.addItem(withTitle: L("live.status.no_camera"))
        } else {
            for cam in cameras {
                cameraPopup.addItem(withTitle: cam.name)
            }
            if camIdx < cameraPopup.numberOfItems {
                cameraPopup.selectItem(at: camIdx)
            }
        }

        let micIdx = max(0, micPopup.indexOfSelectedItem)
        micPopup.removeAllItems()
        if microphones.isEmpty {
            micPopup.addItem(withTitle: L("live.status.no_mic"))
        } else {
            for mic in microphones {
                micPopup.addItem(withTitle: mic.name)
            }
            if micIdx < micPopup.numberOfItems {
                micPopup.selectItem(at: micIdx)
            }
        }

        let resIdx = max(0, resolutionPopup.indexOfSelectedItem)
        resolutionPopup.removeAllItems()
        for res in LiveResolutionOption.presets {
            resolutionPopup.addItem(withTitle: res.title)
        }
        if resIdx < resolutionPopup.numberOfItems {
            resolutionPopup.selectItem(at: resIdx)
        }
    }

    private func refreshOBSAndCMIOStatus() {
        let obs = OBSVirtualCameraBridge.detectStatus(streamURL: client.virtualCameraStreamURL())
        let cmio = CMIOVirtualCameraBridge.inspectStatus()
        obsStatusLabel.stringValue = "\(obs.summaryText)\n\(cmio.hasDeveloperTeamID ? L("vcam.cmio.signed") : L("vcam.cmio.obs_bridge"))"
    }

    // MARK: - Kullanıcı Eylemleri
    @objc private func refreshDevicesClicked() {
        refreshDevices()
        refreshOBSAndCMIOStatus()
    }

    @objc private func addReferenceClicked() {
        let panel = NSOpenPanel()
        panel.title = L("live.panel.add_ref_title")
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.allowedContentTypes = [.png, .jpeg, .heic, .webP, .bmp]
        if panel.runModal() == .OK, !panel.urls.isEmpty {
            Task { await addReferenceFiles(panel.urls) }
        }
    }

    private func addReferenceFiles(_ urls: [URL]) async {
        let paths = urls.map(\.path)
        let defaultName = urls.first?.deletingPathExtension().lastPathComponent ?? L("live.lbl.new_identity")
        do {
            try await client.ensureBackendRunning()
            let added = try await client.addReference(name: defaultName, imagePaths: paths)
            await MainActor.run {
                self.references.insert(added, at: 0)
                self.selectReference(added)
                self.liveStatusLabel.stringValue = Lf("live.status.ref_added", added.name)
            }
        } catch {
            await MainActor.run {
                self.liveStatusLabel.stringValue = Lf("live.status.ref_add_error", error.localizedDescription)
            }
        }
    }

    private func selectReference(_ item: ReferenceFaceItemDTO) {
        selectedReferenceID = item.id
        activeSourcePaths = item.image_paths
        config.source_image_paths = item.image_paths
        rebuildReferencesList()
        scheduleConfigSync()
    }

    @objc private func toggleCameraClicked() {
        if isCameraRunning {
            cameraManager.stop()
            client.disconnectStream()
            isCameraRunning = false
            cameraBtn.title = L("live.btn.start_camera")
            lastDynamicStatusKind = .cameraStopped
            liveStatusLabel.stringValue = L("live.status.camera_stopped")
            return
        }

        Task {
            let camGranted = await CameraCaptureManager.requestCameraPermission()
            guard camGranted else {
                await MainActor.run {
                    self.lastDynamicStatusKind = .cameraDenied
                    self.liveStatusLabel.stringValue = L("live.status.camera_denied")
                    CameraCaptureManager.openCameraPrivacySettings()
                }
                return
            }

            if recordAudioSwitch.state == .on {
                _ = await CameraCaptureManager.requestMicrophonePermissionIfNeeded()
            }

            do {
                try await client.ensureBackendRunning()
                let applied = try await client.updateConfig(config)
                await MainActor.run { self.config = applied }
                client.connectStream()

                let camID = selectedCameraID()
                let micID = selectedMicrophoneID()
                let res = selectedResolution()
                let withMic = (recordAudioSwitch.state == .on)

                try cameraManager.start(
                    cameraID: camID,
                    microphoneID: micID,
                    resolution: res,
                    includeMicrophone: withMic
                )
                await MainActor.run {
                    self.isCameraRunning = true
                    self.cameraBtn.title = L("live.btn.stop_camera")
                    self.previewView.hudResolutionText = "\(res.width)×\(res.height)"
                    self.liveStatusLabel.stringValue = Lf("live.status.camera_active", Int(res.width), Int(res.height), self.config.swapper_model)
                }
            } catch {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = Lf("live.status.camera_start_error", error.localizedDescription)
                }
            }
        }
    }

    @objc private func toggleFaceSwapClicked() {
        config.face_swap_enabled.toggle()
        swapToggleBtn.title = config.face_swap_enabled ? L("live.btn.swap_on") : L("live.btn.swap_off")
        scheduleConfigSync()
    }

    @objc private func viewModeSegmentChanged() {
        switch viewModeSegment.selectedSegment {
        case 0: previewView.viewMode = .aiOnly
        case 2: previewView.viewMode = .rawOnly
        default: previewView.viewMode = .split
        }
    }

    @objc private func toggleMirrorClicked() {
        config.mirror_output.toggle()
        mirrorBtn.title = config.mirror_output ? L("live.btn.mirror_on") : L("live.btn.mirror_off")
        scheduleConfigSync()
    }

    @objc private func toggleRecordClicked() {
        if isRecording {
            Task {
                let entry = await recorder.stopRecording()
                await MainActor.run {
                    self.isRecording = false
                    self.previewView.isRecordingHUD = false
                    self.recordBtn.title = L("live.btn.record_start")
                    self.refreshRecordingsList()
                    if let entry {
                        self.liveStatusLabel.stringValue = Lf("live.status.recording_done", entry.durationSec, URL(fileURLWithPath: entry.primaryFilePath).lastPathComponent)
                    }
                }
            }
            return
        }

        let res = selectedResolution()
        let mode = RecordingTrackMode(rawValue: trackModePopup.selectedItem?.representedObject as? String ?? "") ?? .aiOnly
        let codec = LiveVideoCodec(rawValue: codecPopup.selectedItem?.representedObject as? String ?? "") ?? .h264
        let withAudio = (recordAudioSwitch.state == .on)

        do {
            let dir = try recorder.startRecording(
                mode: mode,
                width: Int(res.width),
                height: Int(res.height),
                codec: codec,
                includeAudio: withAudio
            )
            isRecording = true
            previewView.isRecordingHUD = true
            recordBtn.title = L("live.btn.record_stop")
            liveStatusLabel.stringValue = Lf("live.status.recording_started", dir.lastPathComponent)
        } catch {
            liveStatusLabel.stringValue = Lf("live.status.recording_error", error.localizedDescription)
        }
    }

    @objc private func captureSnapshotClicked() {
        guard let img = latestAICGImage ?? latestRawCGImage else {
            liveStatusLabel.stringValue = L("live.status.snapshot_need_camera")
            return
        }
        do {
            let url = try recorder.captureSnapshot(image: img)
            liveStatusLabel.stringValue = Lf("live.status.snapshot_saved", url.lastPathComponent)
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            liveStatusLabel.stringValue = Lf("live.status.snapshot_error", error.localizedDescription)
        }
    }

    @objc private func openCleanOutputWindowClicked() {
        if virtualOutputWindow == nil {
            virtualOutputWindow = VirtualCameraOutputWindow()
        }
        virtualOutputWindow?.makeKeyAndOrderFront(nil)
        if let cg = latestAICGImage ?? latestRawCGImage {
            virtualOutputWindow?.updateFrame(cg)
        }
    }

    @objc private func openOBSGuideClicked() {
        OBSVirtualCameraBridge.copyStreamURLAndShowGuide(streamURL: client.virtualCameraStreamURL(mode: "ai"))
    }

    @objc private func perfPresetChanged() {
        guard let raw = perfPresetPopup.selectedItem?.representedObject as? String,
              let preset = LivePerformancePreset(rawValue: raw) else { return }
        config.apply(performancePreset: preset)
        applyConfigToControls()
        scheduleConfigSync()
    }

    @objc private func anySettingChanged() {
        readControlsIntoConfig()
        scheduleConfigSync()
    }

    private func readControlsIntoConfig() {
        config.swapper_model = (swapperPopup.selectedItem?.representedObject as? String) ?? config.swapper_model
        config.detector_backend = (detectorPopup.selectedItem?.representedObject as? String) ?? config.detector_backend
        config.pixel_boost = (pixelBoostPopup.selectedItem?.representedObject as? String) ?? config.pixel_boost
        config.identity_strength = identitySlider.doubleValue
        config.use_landmarker_68 = (landmarker68Switch.state == .on)
        config.swap_all_faces = (swapAllFacesSwitch.state == .on)

        config.use_bisenet = (bisenetSwitch.state == .on)
        config.bisenet_model = (bisenetPopup.selectedItem?.representedObject as? String) ?? config.bisenet_model
        let xsegVal = (xsegPopup.selectedItem?.representedObject as? String) ?? "none"
        config.use_xseg = (xsegVal != "none")
        if xsegVal != "none" {
            config.xseg_mode = xsegVal
        }
        config.preserve_glasses = (glassesSwitch.state == .on)
        config.preserve_eyes = (eyesSwitch.state == .on)
        config.preserve_mouth = (mouthSwitch.state == .on)
        config.use_lab_color = (labSwitch.state == .on)
        config.lab_color_strength = labStrengthSlider.doubleValue
        config.use_poisson_blend = (poissonBlendSwitch.state == .on)
        config.sharpen_amount = sharpenSlider.doubleValue
        config.use_temporal_smoothing = (temporalSwitch.state == .on)
        config.restorer_model = (restorerPopup.selectedItem?.representedObject as? String) ?? "none"

        config.restyle_preset = (restylePopup.selectedItem?.representedObject as? String) ?? "none"
        config.restyle_intensity = restyleIntensitySlider.doubleValue
        config.source_image_paths = activeSourcePaths
    }

    private func applyConfigToControls() {
        selectPopup(swapperPopup, id: config.swapper_model)
        selectPopup(detectorPopup, id: config.detector_backend)
        selectPopup(pixelBoostPopup, id: config.pixel_boost)
        selectPopup(bisenetPopup, id: config.bisenet_model)
        selectPopup(xsegPopup, id: config.use_xseg ? config.xseg_mode : "none")
        selectPopup(restorerPopup, id: config.restorer_model)
        landmarker68Switch.state = config.use_landmarker_68 ? .on : .off
        bisenetSwitch.state = config.use_bisenet ? .on : .off
    }

    private func scheduleConfigSync() {
        configSyncTask?.cancel()
        let snapshot = config
        let refName = references.first(where: { $0.id == selectedReferenceID })?.name
        configSyncTask = Task {
            try? await Task.sleep(nanoseconds: 40_000_000)
            guard !Task.isCancelled else { return }
            do {
                let applied = try await client.updateConfig(snapshot)
                await MainActor.run {
                    self.config = applied
                    if !self.isCameraRunning, let refName {
                        self.liveStatusLabel.stringValue = Lf("live.status.config_updated", refName, applied.swapper_model)
                    }
                }
            } catch {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = Lf("live.status.config_error", error.localizedDescription)
                }
            }
        }
    }

    // MARK: - Liste Oluşturucular
    private func rebuildReferencesList() {
        refsStack.arrangedSubviews.forEach {
            refsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        refCountLabel.stringValue = Lf("live.lbl.ref_count", references.count)
        if references.isEmpty {
            setRefsPlaceholder(L("live.lbl.ref_empty"))
            return
        }

        for item in references {
            let isSelected = (item.id == selectedReferenceID)
            let card = NSView()
            card.wantsLayer = true
            card.layer?.cornerRadius = 8
            card.layer?.backgroundColor = (isSelected ? NSColor.controlAccentColor.withAlphaComponent(0.22) : NSColor.white.withAlphaComponent(0.06)).cgColor
            card.layer?.borderWidth = isSelected ? 1.5 : 1.0
            card.layer?.borderColor = (isSelected ? NSColor.controlAccentColor : NSColor.white.withAlphaComponent(0.10)).cgColor

            let imgView = NSImageView()
            if let data = Data(base64Encoded: item.thumbnail_b64) {
                imgView.image = NSImage(data: data)
            }
            imgView.imageScaling = .scaleProportionallyUpOrDown
            imgView.wantsLayer = true
            imgView.layer?.cornerRadius = 6
            imgView.layer?.masksToBounds = true
            imgView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                imgView.widthAnchor.constraint(equalToConstant: 42),
                imgView.heightAnchor.constraint(equalToConstant: 42),
            ])

            let title = NSTextField(labelWithString: item.name)
            title.font = .systemFont(ofSize: 12, weight: .semibold)
            title.textColor = .white
            title.lineBreakMode = .byTruncatingTail

            let sub = NSTextField(labelWithString: isSelected
                ? Lf("live.ref.card_sub_active", item.image_paths.count)
                : Lf("live.ref.card_sub_click", item.image_paths.count)
            )
            sub.font = .systemFont(ofSize: 10.5)
            sub.textColor = isSelected ? .controlAccentColor : .secondaryLabelColor

            let textCol = NSStackView(views: [title, sub])
            textCol.orientation = .vertical
            textCol.alignment = .leading
            textCol.spacing = 2

            let useBtn = NSButton(title: isSelected ? L("live.ref.btn_active") : L("live.ref.btn_select"), target: self, action: #selector(selectRefCardClicked(_:)))
            useBtn.identifier = NSUserInterfaceItemIdentifier(item.id)
            useBtn.bezelStyle = .rounded
            useBtn.controlSize = .small

            let delBtn = NSButton(title: L("live.ref.btn_delete"), target: self, action: #selector(deleteRefCardClicked(_:)))
            delBtn.identifier = NSUserInterfaceItemIdentifier(item.id)
            delBtn.bezelStyle = .rounded
            delBtn.controlSize = .small

            let row = NSStackView(views: [imgView, textCol, useBtn, delBtn])
            row.orientation = .horizontal
            row.alignment = .centerY
            row.spacing = 8
            row.edgeInsets = NSEdgeInsets(top: 6, left: 8, bottom: 6, right: 8)
            row.translatesAutoresizingMaskIntoConstraints = false

            card.addSubview(row)
            NSLayoutConstraint.activate([
                row.leadingAnchor.constraint(equalTo: card.leadingAnchor),
                row.trailingAnchor.constraint(equalTo: card.trailingAnchor),
                row.topAnchor.constraint(equalTo: card.topAnchor),
                row.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            ])
            refsStack.addArrangedSubview(card)
        }
    }

    @objc private func selectRefCardClicked(_ sender: NSButton) {
        guard let id = sender.identifier?.rawValue,
              let item = references.first(where: { $0.id == id }) else { return }
        selectReference(item)
        liveStatusLabel.stringValue = Lf("live.status.ref_switched", item.name)
    }

    @objc private func deleteRefCardClicked(_ sender: NSButton) {
        guard let id = sender.identifier?.rawValue else { return }
        Task {
            try? await client.deleteReference(id: id)
            await MainActor.run {
                self.references.removeAll(where: { $0.id == id })
                if self.selectedReferenceID == id {
                    self.selectedReferenceID = self.references.first?.id
                    self.activeSourcePaths = self.references.first?.image_paths ?? []
                    self.config.source_image_paths = self.activeSourcePaths
                    self.scheduleConfigSync()
                }
                self.rebuildReferencesList()
            }
        }
    }

    private func refreshRecordingsList() {
        recordingsStack.arrangedSubviews.forEach {
            recordingsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        let entries = recorder.loadHistory()
        if entries.isEmpty {
            let lbl = NSTextField(labelWithString: L("live.lbl.recordings_empty"))
            lbl.font = .systemFont(ofSize: 11)
            lbl.textColor = .tertiaryLabelColor
            recordingsStack.addArrangedSubview(lbl)
            return
        }

        for entry in entries.prefix(10) {
            let fileURL = URL(fileURLWithPath: entry.primaryFilePath)
            let nameLbl = NSTextField(labelWithString: "\(fileURL.deletingLastPathComponent().lastPathComponent) (\(String(format: "%.1fs", entry.durationSec)))")
            nameLbl.font = .systemFont(ofSize: 11, weight: .medium)
            nameLbl.textColor = .white
            nameLbl.lineBreakMode = .byTruncatingMiddle

            let openBtn = NSButton(title: L("common.finder"), target: self, action: #selector(revealRecordingClicked(_:)))
            openBtn.identifier = NSUserInterfaceItemIdentifier(entry.primaryFilePath)
            openBtn.bezelStyle = .rounded
            openBtn.controlSize = .small

            let row = NSStackView(views: [nameLbl, openBtn])
            row.orientation = .horizontal
            row.alignment = .centerY
            row.spacing = 6
            recordingsStack.addArrangedSubview(row)
        }
    }

    @objc private func revealRecordingClicked(_ sender: NSButton) {
        guard let path = sender.identifier?.rawValue else { return }
        NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
    }

    private func setRefsPlaceholder(_ text: String) {
        let lbl = NSTextField(wrappingLabelWithString: text)
        lbl.font = .systemFont(ofSize: 11.5)
        lbl.textColor = .tertiaryLabelColor
        refsStack.addArrangedSubview(lbl)
    }

    // MARK: - Seçim Yardımcıları & Arayüz Bileşenleri
    private func selectedCameraID() -> String? {
        let idx = cameraPopup.indexOfSelectedItem
        guard idx >= 0, idx < cameras.count else { return nil }
        return cameras[idx].id
    }

    private func selectedMicrophoneID() -> String? {
        let idx = micPopup.indexOfSelectedItem
        guard idx >= 0, idx < microphones.count else { return nil }
        return microphones[idx].id
    }

    private func selectedResolution() -> LiveResolutionOption {
        let idx = resolutionPopup.indexOfSelectedItem
        guard idx >= 0, idx < LiveResolutionOption.presets.count else {
            return LiveResolutionOption.presets[0]
        }
        return LiveResolutionOption.presets[idx]
    }

    private func populatePopup(_ popup: NSPopUpButton, items: [(String, String)]) {
        popup.removeAllItems()
        for (id, title) in items {
            let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
            item.representedObject = id
            popup.menu?.addItem(item)
        }
    }

    private func selectPopup(_ popup: NSPopUpButton, id: String) {
        for item in popup.itemArray {
            if (item.representedObject as? String) == id {
                popup.select(item)
                return
            }
        }
    }

    private func makeGlassPanel() -> NSView {
        let v = NSVisualEffectView()
        v.material = .hudWindow
        v.blendingMode = .withinWindow
        v.state = .active
        v.appearance = NSAppearance(named: .darkAqua)
        v.wantsLayer = true
        v.layer?.cornerRadius = 12
        v.layer?.borderWidth = 1.0
        v.layer?.borderColor = NSColor.white.withAlphaComponent(0.12).cgColor
        return v
    }

    private func makeScrollContainer(stack: NSStackView) -> NSScrollView {
        let scroll = NSScrollView()
        scroll.drawsBackground = false
        scroll.borderType = .noBorder
        scroll.hasVerticalScroller = true
        scroll.translatesAutoresizingMaskIntoConstraints = false
        let doc = FlippedDocumentView()
        doc.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        doc.addSubview(stack)
        scroll.documentView = doc
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: doc.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: doc.trailingAnchor),
            stack.topAnchor.constraint(equalTo: doc.topAnchor),
            stack.bottomAnchor.constraint(equalTo: doc.bottomAnchor),
            doc.widthAnchor.constraint(equalTo: scroll.contentView.widthAnchor),
        ])
        return scroll
    }

    private func repopulateKeepingSelection(_ popup: NSPopUpButton, items: [(String, String)]) {
        let selectedObj = popup.selectedItem?.representedObject as? String
        let savedIdx = max(0, popup.indexOfSelectedItem)
        populatePopup(popup, items: items)
        if let selectedObj {
            selectPopup(popup, id: selectedObj)
            if (popup.selectedItem?.representedObject as? String) == selectedObj {
                return
            }
        }
        if savedIdx < popup.numberOfItems {
            popup.selectItem(at: savedIdx)
        }
    }

    private func localizedRestyleItems() -> [(String, String)] {
        if restylePresets.isEmpty {
            return defaultRestyleFallback
        }
        let lang = LocalizationManager.shared.currentLanguage
        return restylePresets.map { preset in
            let key = "live.opt.restyle.\(preset.id)"
            let localized = LocalizationStrings.tables[lang]?[key] ?? preset.name
            return (preset.id, localized)
        }
    }

    public func applyLocalization() {
        languageController.syncFromCurrentLanguage()

        for updater in localizationUpdaters {
            updater()
        }

        cameraBtn.title = isCameraRunning ? L("live.btn.stop_camera") : L("live.btn.start_camera")
        swapToggleBtn.title = config.face_swap_enabled ? L("live.btn.swap_on") : L("live.btn.swap_off")
        viewModeSegment.setLabel(L("live.seg.ai"), forSegment: 0)
        viewModeSegment.setLabel(L("live.seg.split"), forSegment: 1)
        viewModeSegment.setLabel(L("live.seg.raw"), forSegment: 2)
        mirrorBtn.title = config.mirror_output ? L("live.btn.mirror_on") : L("live.btn.mirror_off")
        recordBtn.title = isRecording ? L("live.btn.record_stop") : L("live.btn.record_start")
        snapshotBtn.title = L("live.btn.snapshot")
        cleanWindowBtn.title = L("live.btn.clean_window")
        obsGuideBtn.title = L("live.btn.obs_cam")

        repopulateKeepingSelection(perfPresetPopup, items: LivePerformancePreset.allCases.map { ($0.rawValue, $0.displayName) })
        repopulateKeepingSelection(swapperPopup, items: swapperItems)
        repopulateKeepingSelection(detectorPopup, items: detectorItems)
        repopulateKeepingSelection(pixelBoostPopup, items: pixelBoostItems)
        repopulateKeepingSelection(bisenetPopup, items: bisenetItems)
        repopulateKeepingSelection(xsegPopup, items: xsegItems)
        repopulateKeepingSelection(restorerPopup, items: restorerItems)
        repopulateKeepingSelection(restylePopup, items: localizedRestyleItems())
        repopulateKeepingSelection(trackModePopup, items: RecordingTrackMode.allCases.map { ($0.rawValue, $0.displayName) })
        repopulateKeepingSelection(codecPopup, items: LiveVideoCodec.allCases.map { ($0.rawValue, $0.displayName) })

        let resIdx = max(0, resolutionPopup.indexOfSelectedItem)
        resolutionPopup.removeAllItems()
        for res in LiveResolutionOption.presets {
            resolutionPopup.addItem(withTitle: res.title)
        }
        if resIdx < resolutionPopup.numberOfItems {
            resolutionPopup.selectItem(at: resIdx)
        }
        if cameras.isEmpty {
            cameraPopup.removeAllItems()
            cameraPopup.addItem(withTitle: L("live.status.no_camera"))
        }
        if microphones.isEmpty {
            micPopup.removeAllItems()
            micPopup.addItem(withTitle: L("live.status.no_mic"))
        }

        rebuildReferencesList()
        refreshRecordingsList()
        refreshOBSAndCMIOStatus()
        previewView.needsDisplay = true

        switch lastDynamicStatusKind {
        case .ready:
            liveStatusLabel.stringValue = L("live.status.ready")
        case .connecting:
            liveStatusLabel.stringValue = L("live.status.connecting")
        case .readyActive(let name):
            liveStatusLabel.stringValue = Lf("live.status.ready_active", name)
        case .readyPort(let port):
            liveStatusLabel.stringValue = Lf("live.status.ready_port", port)
        case .cameraStopped:
            liveStatusLabel.stringValue = L("live.status.camera_stopped")
        case .cameraDenied:
            liveStatusLabel.stringValue = L("live.status.camera_denied")
        case .noRefWarning:
            liveStatusLabel.stringValue = L("live.status.no_ref_warning")
        }
    }

    private func makeSectionHeaderKey(_ key: String, symbol: String) -> NSView {
        let icon = NSImageView(image: NSImage(systemSymbolName: symbol, accessibilityDescription: nil) ?? NSImage())
        icon.contentTintColor = .controlAccentColor
        let lbl = NSTextField(labelWithString: L(key))
        lbl.font = .systemFont(ofSize: 12.5, weight: .bold)
        lbl.textColor = .white
        localizationUpdaters.append { lbl.stringValue = L(key) }
        let row = NSStackView(views: [icon, lbl, NSView()])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 6
        return row
    }

    private func makeActionButtonKey(_ key: String, symbol: String, action: Selector) -> NSButton {
        let btn = NSButton(title: " \(L(key))", target: self, action: action)
        btn.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        btn.imagePosition = .imageLeading
        btn.bezelStyle = .rounded
        btn.controlSize = .regular
        localizationUpdaters.append { btn.title = " \(L(key))" }
        return btn
    }

    private func labeledRowKey(_ key: String, _ control: NSView) -> NSView {
        let lbl = NSTextField(labelWithString: L(key))
        lbl.font = .systemFont(ofSize: 11.5)
        lbl.textColor = .secondaryLabelColor
        lbl.lineBreakMode = .byTruncatingTail
        lbl.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([lbl.widthAnchor.constraint(equalToConstant: 112)])
        localizationUpdaters.append { lbl.stringValue = L(key) }

        let row = NSStackView(views: [lbl, control])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 8
        return row
    }

    private func switchRowKey(_ key: String, _ toggle: NSSwitch) -> NSView {
        toggle.controlSize = .small
        let lbl = NSTextField(labelWithString: L(key))
        lbl.font = .systemFont(ofSize: 11.5)
        lbl.textColor = .white
        lbl.lineBreakMode = .byTruncatingTail
        localizationUpdaters.append { lbl.stringValue = L(key) }
        let row = NSStackView(views: [lbl, NSView(), toggle])
        row.orientation = .horizontal
        row.alignment = .centerY
        return row
    }

    private func makeSeparator() -> NSView {
        let box = NSBox()
        box.boxType = .separator
        return box
    }
}
