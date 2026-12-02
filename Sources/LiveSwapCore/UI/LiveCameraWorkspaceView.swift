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

    public func openVirtualOutputWindowForTesting() {
        openCleanOutputWindowClicked()
    }

    // MARK: - Üst ve Orta Kontroller
    private let cameraBtn = NSButton(title: "Kamerayı Başlat", target: nil, action: nil)
    private let swapToggleBtn = NSButton(title: "Face-Swap: Açık", target: nil, action: nil)
    private lazy var viewModeSegment = NSSegmentedControl(
        labels: ["AI Çıkış", "Bölünmüş", "Ham"],
        trackingMode: .selectOne,
        target: self,
        action: #selector(viewModeSegmentChanged)
    )
    private let mirrorBtn = NSButton(title: "Aynala", target: nil, action: nil)
    private let recordBtn = NSButton(title: "Kayıt Başlat", target: nil, action: nil)
    private let snapshotBtn = NSButton(title: "Anlık Fotoğraf", target: nil, action: nil)
    private let cleanWindowBtn = NSButton(title: "Temiz Çıkış Penceresi", target: nil, action: nil)
    private let obsGuideBtn = NSButton(title: "OBS Sanal Kamera", target: nil, action: nil)

    private let previewView = LiveSplitPreviewView(frame: .zero)
    private let liveStatusLabel = NSTextField(labelWithString: "Hazır — Apple Silicon CoreML + Yerel Restyle + VideoToolbox")

    // MARK: - Sol Sütun Kontrolleri
    private let cameraPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let micPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let resolutionPopup = NSPopUpButton(frame: .zero, pullsDown: false)
    private let refCountLabel = NSTextField(labelWithString: "0 kayıtlı referans yüz")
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
    private let obsStatusLabel = NSTextField(labelWithString: "OBS durumu denetleniyor...")

    private let swapperItems: [(String, String)] = [
        ("simswap_512", "SimSwap 512 (Dengeli Net)"),
        ("inswapper_128", "InSwapper 128 (En Hızlı)"),
        ("ghost_1_256", "Ghost 1 (Doğal Işık)"),
        ("hyperswap_1a_256", "HyperSwap 1A (Doğal)"),
        ("hyperswap_1b_256", "HyperSwap 1B (Kimlik)"),
        ("hyperswap_1c_256", "HyperSwap 1C (Dengeli)"),
        ("alphaface_256", "AlphaFace 256 (Zor Açı)"),
        ("uniface_256", "UniFace 256 (FFHQ)")
    ]

    private let detectorItems: [(String, String)] = [
        ("yunet", "YuNet (Canlı Hızlı)"),
        ("buffalo_l", "Buffalo-L / SCRFD (En Doğru)")
    ]

    private let pixelBoostItems: [(String, String)] = [
        ("1x", "1× Model Boyutu (Canlı Önerilen)"),
        ("512x512", "512×512 (Pixel Boost)")
    ]

    private let bisenetItems: [(String, String)] = [
        ("bisenet_18", "BiSeNet-18 (Hızlı)"),
        ("bisenet_34", "BiSeNet-34 (Hassas)")
    ]

    private let xsegItems: [(String, String)] = [
        ("none", "Kapalı (Hız Modu)"),
        ("xseg_1", "XSeg v1 (El/Saç Oklüzyonu)")
    ]

    private let restorerItems: [(String, String)] = [
        ("none", "Kapalı (Önerilen Canlı)"),
        ("gfpgan_1.4", "GFPGAN v1.4 (CoreML Hızlı)"),
        ("gpen_bfr_512", "GPEN-BFR 512 (CoreML)")
    ]

    private let defaultRestyleFallback: [(String, String)] = [
        ("none", "Kapalı (Doğal)"),
        ("cinematic", "Sinematik • Teal & Orange"),
        ("anime", "Anime / Çizgi Film"),
        ("cyberpunk", "Neon Cyberpunk"),
        ("noir", "Film Noir (Siyah-Beyaz)"),
        ("oil_paint", "Yağlı Boya"),
        ("studio_portrait", "Stüdyo Portre"),
        ("vintage_35mm", "35mm Retro Film"),
        ("sketch", "Karakalem Eskiz")
    ]

    public init(autoBootBackend: Bool = true) {
        super.init(frame: NSRect(x: 0, y: 0, width: 1240, height: 740))
        wantsLayer = true
        registerForDraggedTypes([.fileURL])

        buildLayout()
        wireCallbacks()
        refreshDevices()
        refreshRecordingsList()
        refreshOBSAndCMIOStatus()

        if autoBootBackend {
            bootAndLoadRemoteData()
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
        cameraBtn.title = "Kamerayı Başlat"
        if isRecording {
            Task {
                _ = await recorder.stopRecording()
                await MainActor.run {
                    self.isRecording = false
                    self.previewView.isRecordingHUD = false
                    self.recordBtn.title = "Kayıt Başlat"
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

        let refreshDevBtn = makeActionButton("Cihazları Yenile", symbol: "arrow.clockwise", action: #selector(refreshDevicesClicked))
        let addRefBtn = makeActionButton("Referans Yüz Ekle (Sürükle / Seç)", symbol: "person.crop.circle.badge.plus", action: #selector(addReferenceClicked))

        refCountLabel.font = .systemFont(ofSize: 11.5, weight: .semibold)
        refCountLabel.textColor = .controlAccentColor

        refsStack.orientation = .vertical
        refsStack.alignment = .width
        refsStack.spacing = 6

        let refScroll = makeScrollContainer(stack: refsStack)
        setRefsPlaceholder("Henüz kayıtlı yüz yok. Bir yüz fotoğrafı sürükleyip bırakın veya yukarıdan ekleyin.")

        recordingsStack.orientation = .vertical
        recordingsStack.alignment = .width
        recordingsStack.spacing = 5
        let recScroll = makeScrollContainer(stack: recordingsStack)

        let topStack = NSStackView(views: [
            makeSectionHeader("1. Kamera ve Ses", symbol: "video.fill"),
            labeledRow("Kamera", cameraPopup),
            labeledRow("Mikrofon", micPopup),
            labeledRow("Çözünürlük", resolutionPopup),
            refreshDevBtn,
            makeSeparator(),
            makeSectionHeader("2. Referans Yüz Kütüphanesi", symbol: "person.2.crop.square.stack"),
            addRefBtn,
            refCountLabel,
        ])
        topStack.orientation = .vertical
        topStack.alignment = .width
        topStack.spacing = 7
        topStack.translatesAutoresizingMaskIntoConstraints = false

        let recHeader = makeSectionHeader("Son Canlı Kayıtlar", symbol: "folder.fill")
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

        let row1 = NSStackView(views: [cameraBtn, swapToggleBtn, viewModeSegment, mirrorBtn, NSView()])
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
            makeSectionHeader("1. Hız / Kalite Profili", symbol: "gauge.with.dots.needle.67percent"),
            labeledRow("Profil", perfPresetPopup),
            makeSeparator(),
            makeSectionHeader("2. Canlı Face-Swap Motoru", symbol: "wand.and.stars"),
            labeledRow("Swap Motoru", swapperPopup),
            labeledRow("Dedektör", detectorPopup),
            labeledRow("Pixel Boost", pixelBoostPopup),
            labeledRow("Kimlik Gücü", identitySlider),
            switchRow("68→5 Hassas Landmark", landmarker68Switch),
            switchRow("Tüm Yüzleri Değiştir", swapAllFacesSwitch),
            makeSeparator(),
            makeSectionHeader("3. Maske, Oklüzyon & Renk", symbol: "face.dashed"),
            switchRow("BiSeNet Yüz Maskesi", bisenetSwitch),
            labeledRow("BiSeNet Modeli", bisenetPopup),
            labeledRow("Oklüzyon (XSeg)", xsegPopup),
            switchRow("Gözlüğü Koru", glassesSwitch),
            switchRow("Gözleri Koru", eyesSwitch),
            switchRow("Ağzı Koru", mouthSwitch),
            switchRow("Cilt LAB Renk Uyumu", labSwitch),
            labeledRow("Renk Uyumu Gücü", labStrengthSlider),
            switchRow("Poisson Harmanlama (Doğal Işık)", poissonBlendSwitch),
            labeledRow("Keskinleştirme", sharpenSlider),
            switchRow("One-Euro Stabilizasyon", temporalSwitch),
            labeledRow("Hızlı Restorasyon", restorerPopup),
            makeSeparator(),
            makeSectionHeader("4. Yerel Stil Transferi (Restyle)", symbol: "paintpalette.fill"),
            labeledRow("Canlı Stil", restylePopup),
            labeledRow("Stil Yoğunluğu", restyleIntensitySlider),
            makeSeparator(),
            makeSectionHeader("5. Sanal Kamera & Kayıt", symbol: "record.circle"),
            labeledRow("Kayıt Kanalı", trackModePopup),
            labeledRow("Video Kodlayıcı", codecPopup),
            switchRow("Mikrofon Sesi Kaydet", recordAudioSwitch),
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
                    let activeName = self.references.first(where: { $0.id == self.selectedReferenceID })?.name ?? "Seçilmedi"
                    if self.activeSourcePaths.isEmpty {
                        self.liveStatusLabel.stringValue = "Uyarı: Referans yüz seçilmediği için ham kamera gösteriliyor."
                    } else {
                        self.liveStatusLabel.stringValue = String(
                            format: "Aktif Yüz: %@ • Değiştirilen Yüz: %u • %.1f FPS (%.0f ms)",
                            activeName,
                            decoded.swappedFaces,
                            decoded.fps,
                            decoded.elapsedMs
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
        liveStatusLabel.stringValue = "Canlı AI motoru bağlanıyor..."
        Task {
            do {
                try await client.ensureBackendRunning()
                let presets = try? await client.fetchPresets()
                let items = (try? await client.listReferences()) ?? []

                await MainActor.run {
                    if let presets, !presets.isEmpty {
                        self.restylePresets = presets
                        self.populatePopup(self.restylePopup, items: presets.map { ($0.id, $0.name) })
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
                        self.liveStatusLabel.stringValue = "Canlı AI Motoru Hazır • Aktif Yüz: \(activeName)"
                    } else {
                        self.liveStatusLabel.stringValue = "Canlı AI Motoru Hazır (Port \(self.client.port)) • Referans yüz seçin"
                    }
                }
            } catch {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = "Motor / Kimlik Hatası: \(error.localizedDescription)"
                }
            }
        }
    }

    private func refreshDevices() {
        cameras = CameraCaptureManager.availableCameras()
        microphones = CameraCaptureManager.availableMicrophones()

        cameraPopup.removeAllItems()
        if cameras.isEmpty {
            cameraPopup.addItem(withTitle: "Kamera bulunamadı")
        } else {
            for cam in cameras {
                cameraPopup.addItem(withTitle: cam.name)
            }
        }

        micPopup.removeAllItems()
        if microphones.isEmpty {
            micPopup.addItem(withTitle: "Mikrofon bulunamadı")
        } else {
            for mic in microphones {
                micPopup.addItem(withTitle: mic.name)
            }
        }

        resolutionPopup.removeAllItems()
        for res in LiveResolutionOption.presets {
            resolutionPopup.addItem(withTitle: res.title)
        }
    }

    private func refreshOBSAndCMIOStatus() {
        let obs = OBSVirtualCameraBridge.detectStatus(streamURL: client.virtualCameraStreamURL())
        let cmio = CMIOVirtualCameraBridge.inspectStatus()
        obsStatusLabel.stringValue = "\(obs.summaryText)\n\(cmio.hasDeveloperTeamID ? "CMIO: İmzalı" : "Sanal Kamera: OBS MJPEG/Pencere Köprüsü")"
    }

    // MARK: - Kullanıcı Eylemleri
    @objc private func refreshDevicesClicked() {
        refreshDevices()
        refreshOBSAndCMIOStatus()
    }

    @objc private func addReferenceClicked() {
        let panel = NSOpenPanel()
        panel.title = "Referans Yüz Fotoğrafları Seç (Çoklu Açı Desteklenir)"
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
        let defaultName = urls.first?.deletingPathExtension().lastPathComponent ?? "Yeni Kimlik"
        do {
            try await client.ensureBackendRunning()
            let added = try await client.addReference(name: defaultName, imagePaths: paths)
            await MainActor.run {
                self.references.insert(added, at: 0)
                self.selectReference(added)
                self.liveStatusLabel.stringValue = "Referans eklendi: \(added.name)"
            }
        } catch {
            await MainActor.run {
                self.liveStatusLabel.stringValue = "Referans eklenemedi: \(error.localizedDescription)"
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
            cameraBtn.title = "Kamerayı Başlat"
            liveStatusLabel.stringValue = "Kamera akışı durduruldu."
            return
        }

        Task {
            let camGranted = await CameraCaptureManager.requestCameraPermission()
            guard camGranted else {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = "Kamera izni reddedildi — Sistem Ayarları -> Gizlilik -> Kamera'dan izin verin."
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
                    self.cameraBtn.title = "Kamerayı Durdur"
                    self.previewView.hudResolutionText = "\(res.width)×\(res.height)"
                    self.liveStatusLabel.stringValue = "Canlı akış aktif (\(res.width)×\(res.height) • \(self.config.swapper_model))."
                }
            } catch {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = "Kamera başlatılamadı: \(error.localizedDescription)"
                }
            }
        }
    }

    @objc private func toggleFaceSwapClicked() {
        config.face_swap_enabled.toggle()
        swapToggleBtn.title = config.face_swap_enabled ? "Face-Swap: Açık" : "Face-Swap: Kapalı"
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
        mirrorBtn.title = config.mirror_output ? "Ayna: Açık" : "Aynala"
        scheduleConfigSync()
    }

    @objc private func toggleRecordClicked() {
        if isRecording {
            Task {
                let entry = await recorder.stopRecording()
                await MainActor.run {
                    self.isRecording = false
                    self.previewView.isRecordingHUD = false
                    self.recordBtn.title = "Kayıt Başlat"
                    self.refreshRecordingsList()
                    if let entry {
                        self.liveStatusLabel.stringValue = String(format: "Kayıt tamamlandı (%.1f sn): %@", entry.durationSec, URL(fileURLWithPath: entry.primaryFilePath).lastPathComponent)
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
            recordBtn.title = "Kaydı Durdur"
            liveStatusLabel.stringValue = "VideoToolbox kaydı başladı: \(dir.lastPathComponent)"
        } catch {
            liveStatusLabel.stringValue = "Kayıt başlatılamadı: \(error.localizedDescription)"
        }
    }

    @objc private func captureSnapshotClicked() {
        guard let img = latestAICGImage ?? latestRawCGImage else {
            liveStatusLabel.stringValue = "Anlık fotoğraf için önce kamerayı başlatın."
            return
        }
        do {
            let url = try recorder.captureSnapshot(image: img)
            liveStatusLabel.stringValue = "Anlık fotoğraf kaydedildi: \(url.lastPathComponent)"
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            liveStatusLabel.stringValue = "Fotoğraf kaydedilemedi: \(error.localizedDescription)"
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
                        self.liveStatusLabel.stringValue = "Ayar güncellendi • Aktif Yüz: \(refName) (\(applied.swapper_model))"
                    }
                }
            } catch {
                await MainActor.run {
                    self.liveStatusLabel.stringValue = "Ayar/Yüz yükleme hatası: \(error.localizedDescription)"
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
        refCountLabel.stringValue = "\(references.count) kayıtlı referans yüz"
        if references.isEmpty {
            setRefsPlaceholder("Henüz kayıtlı yüz yok. Bir yüz fotoğrafı sürükleyip bırakın veya yukarıdan ekleyin.")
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

            let sub = NSTextField(labelWithString: "\(item.image_paths.count) açı • \(isSelected ? "Aktif Yüz" : "Seçmek için tıkla")")
            sub.font = .systemFont(ofSize: 10.5)
            sub.textColor = isSelected ? .controlAccentColor : .secondaryLabelColor

            let textCol = NSStackView(views: [title, sub])
            textCol.orientation = .vertical
            textCol.alignment = .leading
            textCol.spacing = 2

            let useBtn = NSButton(title: isSelected ? "Aktif" : "Seç", target: self, action: #selector(selectRefCardClicked(_:)))
            useBtn.identifier = NSUserInterfaceItemIdentifier(item.id)
            useBtn.bezelStyle = .rounded
            useBtn.controlSize = .small

            let delBtn = NSButton(title: "Sil", target: self, action: #selector(deleteRefCardClicked(_:)))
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
        liveStatusLabel.stringValue = "Aktif yüz değiştirildi: \(item.name)"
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
            let lbl = NSTextField(labelWithString: "Henüz kayıt yok (~/Movies/LiveSwapStudio).")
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

            let openBtn = NSButton(title: "Finder", target: self, action: #selector(revealRecordingClicked(_:)))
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

    private func makeSectionHeader(_ text: String, symbol: String) -> NSView {
        let icon = NSImageView(image: NSImage(systemSymbolName: symbol, accessibilityDescription: nil) ?? NSImage())
        icon.contentTintColor = .controlAccentColor
        let lbl = NSTextField(labelWithString: text)
        lbl.font = .systemFont(ofSize: 12.5, weight: .bold)
        lbl.textColor = .white
        let row = NSStackView(views: [icon, lbl, NSView()])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 6
        return row
    }

    private func makeActionButton(_ title: String, symbol: String, action: Selector) -> NSButton {
        let btn = NSButton(title: " \(title)", target: self, action: action)
        btn.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        btn.imagePosition = .imageLeading
        btn.bezelStyle = .rounded
        btn.controlSize = .regular
        return btn
    }

    private func labeledRow(_ labelText: String, _ control: NSView) -> NSView {
        let lbl = NSTextField(labelWithString: labelText)
        lbl.font = .systemFont(ofSize: 11.5)
        lbl.textColor = .secondaryLabelColor
        lbl.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([lbl.widthAnchor.constraint(equalToConstant: 112)])

        let row = NSStackView(views: [lbl, control])
        row.orientation = .horizontal
        row.alignment = .centerY
        row.spacing = 8
        return row
    }

    private func switchRow(_ labelText: String, _ toggle: NSSwitch) -> NSView {
        toggle.controlSize = .small
        let lbl = NSTextField(labelWithString: labelText)
        lbl.font = .systemFont(ofSize: 11.5)
        lbl.textColor = .white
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
