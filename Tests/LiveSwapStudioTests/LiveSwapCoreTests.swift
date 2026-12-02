import AppKit
import CoreGraphics
import CoreMedia
import Foundation
import Testing
@testable import LiveSwapCore

@Suite("LiveSwap Studio Çekirdek ve Canlı Arayüz Testleri", .serialized)
struct LiveSwapCoreTests {
    private func makeSolidCGImage(width: Int, height: Int, r: CGFloat, g: CGFloat, b: CGFloat) throws -> CGImage {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let ctx = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ))
        ctx.setFillColor(red: r, green: g, blue: b, alpha: 1.0)
        ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
        return try #require(ctx.makeImage())
    }

    @Test("LiveBinaryFrameCodec LSF1 ve LSR1 paketleme/çözümleme tutarlılığı")
    func binaryCodecRoundtrip() throws {
        let payload = Data([0xFF, 0xD8, 0xFF, 0xE0, 0x11, 0x22, 0x33, 0x44])
        let packedReq = LiveBinaryFrameCodec.packRequest(payload: payload, flags: 0, width: 1280, height: 720)
        #expect(packedReq.count == LiveBinaryFrameCodec.requestHeaderSize + payload.count)
        #expect(String(data: packedReq.prefix(4), encoding: .utf8) == "LSF1")

        // LSR1 sahte yanıt paketi üret ve çöz
        var resp = Data("LSR1".utf8)
        func appendU32(_ v: UInt32) {
            var le = v.littleEndian
            withUnsafeBytes(of: &le) { resp.append(contentsOf: $0) }
        }
        appendU32(0) // flags
        appendU32(1280) // width
        appendU32(720) // height
        appendU32(Float(18.5).bitPattern) // elapsed_ms
        appendU32(2) // swapped_faces
        appendU32(Float(29.8).bitPattern) // fps
        resp.append(payload)

        let decoded = try #require(LiveBinaryFrameCodec.unpackResponse(resp))
        #expect(decoded.width == 1280)
        #expect(decoded.height == 720)
        #expect(decoded.swappedFaces == 2)
        #expect(abs(decoded.elapsedMs - 18.5) < 0.01)
        #expect(abs(decoded.fps - 29.8) < 0.05)
        #expect(decoded.jpegData == payload)
    }

    @Test("LiveSessionConfigDTO profilleri doğru motor ve dedektör ayarlar")
    func configPresetApplication() {
        var cfg = LiveSessionConfigDTO()
        #expect(cfg.swapper_model == "simswap_512")
        #expect(cfg.detector_backend == "yunet")

        cfg.apply(performancePreset: .fast)
        #expect(cfg.swapper_model == "inswapper_128")
        #expect(cfg.use_xseg == false)

        cfg.apply(performancePreset: .quality)
        #expect(cfg.swapper_model == "hyperswap_1a_256")
        #expect(cfg.detector_backend == "buffalo_l")
        #expect(cfg.use_landmarker_68 == true)
        #expect(cfg.use_xseg == true)
    }

    @MainActor
    @Test("LiveSplitPreviewView bölünmüş ekran ve tek ekran çizimi doğru")
    func liveSplitPreviewDrawsCorrectly() throws {
        _ = NSApplication.shared
        let view = LiveSplitPreviewView(frame: NSRect(x: 0, y: 0, width: 640, height: 360))
        #expect(view.viewMode == .aiOnly)
        let redCG = try makeSolidCGImage(width: 640, height: 360, r: 1, g: 0, b: 0)
        let greenCG = try makeSolidCGImage(width: 640, height: 360, r: 0, g: 1, b: 0)

        view.viewMode = .split
        view.setSplitRatio(0.50)
        view.updateImages(rawCG: redCG, aiCG: greenCG)

        let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)

        let leftColor = rep.colorAt(x: rep.pixelsWide / 4, y: rep.pixelsHigh / 2)?.usingColorSpace(.sRGB)
        let rightColor = rep.colorAt(x: (rep.pixelsWide * 3) / 4, y: rep.pixelsHigh / 2)?.usingColorSpace(.sRGB)
        #expect((leftColor?.redComponent ?? 0) > 0.7)
        #expect((rightColor?.greenComponent ?? 0) > 0.7)
    }

    @MainActor
    @Test("LiveSwapMainWindow ve LiveCameraWorkspaceView çökmeden tam boy açılır")
    func mainWindowAndVirtualOutputOpenCleanly() {
        _ = NSApplication.shared
        let win = LiveSwapMainWindow(autoBootBackend: false)
        win.contentView?.layoutSubtreeIfNeeded()

        #expect(win.frame.width >= 1200)
        #expect(win.frame.height >= 800)
        #expect(win.workspaceView.leftPaneFrameForTesting.width == 280)
        #expect(win.workspaceView.rightPaneFrameForTesting.width == 330)
        #expect(win.workspaceView.centerPaneFrameForTesting.width >= 420)

        win.workspaceView.openVirtualOutputWindowForTesting()
        #expect(win.workspaceView.virtualOutputWindowForTesting != nil)
        win.workspaceView.virtualOutputWindowForTesting?.close()
        win.close()

        let obsStatus = OBSVirtualCameraBridge.detectStatus(streamURL: LiveEngineClient.shared.virtualCameraStreamURL())
        #expect(obsStatus.streamURLString.contains("/live/stream.mjpg"))
    }

    @Test("LiveMultiTrackRecorder VideoToolbox ile gerçek MP4 üretir")
    func multiTrackRecorderWritesValidMP4() async throws {
        let tmpDir = FileManager.default.temporaryDirectory.appendingPathComponent("LiveSwapRecTest_\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: tmpDir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmpDir) }

        let recorder = LiveMultiTrackRecorder(rootDirectory: tmpDir)
        let outDir = try recorder.startRecording(mode: .multiTrackAll, width: 320, height: 180, codec: .h264, includeAudio: false)
        let rawCG = try makeSolidCGImage(width: 320, height: 180, r: 0.9, g: 0.2, b: 0.2)
        let aiCG = try makeSolidCGImage(width: 320, height: 180, r: 0.2, g: 0.8, b: 0.9)

        for i in 0..<8 {
            let pts = CMTime(value: CMTimeValue(i), timescale: 30)
            recorder.appendFrames(rawImage: rawCG, aiImage: aiCG, pts: pts)
            try await Task.sleep(nanoseconds: 20_000_000)
        }

        let entry = try #require(await recorder.stopRecording())
        let aiMP4 = outDir.appendingPathComponent("ai.mp4")
        let camMP4 = outDir.appendingPathComponent("camera.mp4")
        let splitMP4 = outDir.appendingPathComponent("split.mp4")
        #expect(FileManager.default.fileExists(atPath: aiMP4.path))
        #expect(FileManager.default.fileExists(atPath: camMP4.path))
        #expect(FileManager.default.fileExists(atPath: splitMP4.path))

        let attrs = try FileManager.default.attributesOfItem(atPath: entry.primaryFilePath)
        let bytes = (attrs[.size] as? NSNumber)?.intValue ?? 0
        #expect(bytes > 1000, "Kayıt hatası: \(recorder.lastRecorderError ?? "bilinmiyor")")
    }

    @Test("CameraCaptureManager geçersiz cihazda fırlatır ve tekrarlı stop çökmez")
    func cameraManagerHandlesInvalidDeviceAndRepeatedStopSafely() {
        let manager = CameraCaptureManager()
        #expect(throws: Error.self) {
            try manager.start(
                cameraID: "olmayan-kamera-id-test",
                microphoneID: nil,
                resolution: LiveResolutionOption.presets[0],
                includeMicrophone: false
            )
        }
        manager.stop()
        manager.stop()
        #expect(manager.isRunning == false)
    }

    @Test("6 dil sözlüğü eksik veya boş anahtar içermez")
    func localizationTablesHaveFullKeyParity() throws {
        let trTable = try #require(LocalizationStrings.tables[.tr])
        let expectedKeys = Set(trTable.keys)
        #expect(!expectedKeys.isEmpty)

        for lang in AppLanguage.allCases {
            let table = try #require(LocalizationStrings.tables[lang])
            #expect(Set(table.keys) == expectedKeys)
            for key in expectedKeys {
                let value = try #require(table[key])
                #expect(!value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    @MainActor
    @Test("Canlı dil değişimi yeniden başlatmadan pencere ve kontrolleri günceller")
    func runtimeLanguageSwitchUpdatesLiveUI() async {
        _ = NSApplication.shared
        let previous = LocalizationManager.shared.currentLanguage
        defer { LocalizationManager.shared.setLanguage(previous, persist: false) }

        LocalizationManager.shared.setLanguage(.tr, persist: false)
        let win = LiveSwapMainWindow(autoBootBackend: false)
        win.contentView?.layoutSubtreeIfNeeded()

        for lang in [AppLanguage.en, .de, .es, .fr, .it, .tr] {
            LocalizationManager.shared.setLanguage(lang, persist: false)
            await Task.yield()
            win.contentView?.layoutSubtreeIfNeeded()

            #expect(win.title == LocalizationManager.shared.text("liveswap.window.title", language: lang))
            #expect(LivePerformancePreset.balanced.displayName == LocalizationManager.shared.text("model.preset.balanced", language: lang))
            #expect(win.workspaceView.cameraButtonTitleForTesting == LocalizationManager.shared.text("live.btn.start_camera", language: lang))
            #expect(win.workspaceView.leftPaneFrameForTesting.width == 280)
            #expect(win.workspaceView.rightPaneFrameForTesting.width == 330)
            #expect(win.workspaceView.centerPaneFrameForTesting.width >= 420)
        }

        win.close()
    }
}
