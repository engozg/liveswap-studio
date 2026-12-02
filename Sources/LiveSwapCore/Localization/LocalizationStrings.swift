import Foundation

public enum LocalizationStrings {
    private typealias Row = (
        tr: String,
        en: String,
        de: String,
        es: String,
        fr: String,
        it: String
    )

    public static let tables: [AppLanguage: [String: String]] = buildTables()

    private static func buildTables() -> [AppLanguage: [String: String]] {
        var trMap: [String: String] = [:]
        var enMap: [String: String] = [:]
        var deMap: [String: String] = [:]
        var esMap: [String: String] = [:]
        var frMap: [String: String] = [:]
        var itMap: [String: String] = [:]

        for (key, row) in entries {
            trMap[key] = row.tr
            enMap[key] = row.en
            deMap[key] = row.de
            esMap[key] = row.es
            frMap[key] = row.fr
            itMap[key] = row.it
        }

        return [
            .tr: trMap,
            .en: enMap,
            .de: deMap,
            .es: esMap,
            .fr: frMap,
            .it: itMap,
        ]
    }

    private static let entries: [String: Row] = [
        // MARK: - Common & Menu Bar
        "common.ok": (
            tr: "Tamam",
            en: "OK",
            de: "OK",
            es: "Aceptar",
            fr: "OK",
            it: "OK"
        ),
        "common.cancel": (
            tr: "İptal",
            en: "Cancel",
            de: "Abbrechen",
            es: "Cancelar",
            fr: "Annuler",
            it: "Annulla"
        ),
        "common.finder": (
            tr: "Finder",
            en: "Finder",
            de: "Finder",
            es: "Finder",
            fr: "Finder",
            it: "Finder"
        ),
        "common.unselected": (
            tr: "Seçilmedi",
            en: "Not Selected",
            de: "Nicht gewählt",
            es: "Sin seleccionar",
            fr: "Non sélectionné",
            it: "Non selezionato"
        ),
        "common.unknown_error": (
            tr: "Bilinmeyen hata",
            en: "Unknown error",
            de: "Unbekannter Fehler",
            es: "Error desconocido",
            fr: "Erreur inconnue",
            it: "Errore sconosciuto"
        ),
        "menu.about_app": (
            tr: "%@ Hakkında",
            en: "About %@",
            de: "Über %@",
            es: "Acerca de %@",
            fr: "À propos de %@",
            it: "Informazioni su %@"
        ),
        "menu.hide": (
            tr: "Gizle",
            en: "Hide",
            de: "Ausblenden",
            es: "Ocultar",
            fr: "Masquer",
            it: "Nascondi"
        ),
        "menu.quit": (
            tr: "Çıkış",
            en: "Quit",
            de: "Beenden",
            es: "Salir",
            fr: "Quitter",
            it: "Esci"
        ),
        "menu.window": (
            tr: "Pencere",
            en: "Window",
            de: "Fenster",
            es: "Ventana",
            fr: "Fenêtre",
            it: "Finestra"
        ),
        "menu.minimize": (
            tr: "Simge Durumuna Küçült",
            en: "Minimize",
            de: "Minimieren",
            es: "Minimizar",
            fr: "Réduire",
            it: "Contrai"
        ),
        "menu.close": (
            tr: "Kapat",
            en: "Close",
            de: "Schließen",
            es: "Cerrar",
            fr: "Fermer",
            it: "Chiudi"
        ),
        "menu.language": (
            tr: "Dil",
            en: "Language",
            de: "Sprache",
            es: "Idioma",
            fr: "Langue",
            it: "Lingua"
        ),

        // MARK: - LiveModels
        "model.preset.fast": (
            tr: "Ultra Hızlı (30+ FPS)",
            en: "Ultra Fast (30+ FPS)",
            de: "Ultraschnell (30+ FPS)",
            es: "Ultrarrápido (30+ FPS)",
            fr: "Ultra Rapide (30+ FPS)",
            it: "Ultra Veloce (30+ FPS)"
        ),
        "model.preset.balanced": (
            tr: "Dengeli Canlı (Önerilen)",
            en: "Balanced Live (Recommended)",
            de: "Ausgewogen Live (Empfohlen)",
            es: "En Vivo Equilibrado (Rec.)",
            fr: "Live Équilibré (Recommandé)",
            it: "Live Bilanciato (Consigliato)"
        ),
        "model.preset.quality": (
            tr: "Yüksek Kalite",
            en: "High Quality",
            de: "Hohe Qualität",
            es: "Alta Calidad",
            fr: "Haute Qualité",
            it: "Alta Qualità"
        ),
        "model.preset.custom": (
            tr: "Özel Ayarlar",
            en: "Custom Settings",
            de: "Benutzerdefiniert",
            es: "Ajustes Personalizados",
            fr: "Paramètres Personnalisés",
            it: "Impostazioni Personalizzate"
        ),
        "model.viewmode.ai": (
            tr: "AI Çıkış",
            en: "AI Output",
            de: "KI-Ausgabe",
            es: "Salida IA",
            fr: "Sortie IA",
            it: "Uscita IA"
        ),
        "model.viewmode.split": (
            tr: "Bölünmüş",
            en: "Split View",
            de: "Geteilt",
            es: "Dividido",
            fr: "Divisé",
            it: "Diviso"
        ),
        "model.viewmode.raw": (
            tr: "Ham Kamera",
            en: "Raw Camera",
            de: "Rohkamera",
            es: "Cámara Bruta",
            fr: "Caméra Brute",
            it: "Camera Grezza"
        ),
        "model.track.ai_only": (
            tr: "Yalnız AI Çıkış (.mp4)",
            en: "AI Output Only (.mp4)",
            de: "Nur KI-Ausgabe (.mp4)",
            es: "Solo Salida IA (.mp4)",
            fr: "Sortie IA Uniquement (.mp4)",
            it: "Solo Uscita IA (.mp4)"
        ),
        "model.track.raw_only": (
            tr: "Yalnız Ham Kamera (.mp4)",
            en: "Raw Camera Only (.mp4)",
            de: "Nur Rohkamera (.mp4)",
            es: "Solo Cámara Bruta (.mp4)",
            fr: "Caméra Brute Uniquement (.mp4)",
            it: "Solo Camera Grezza (.mp4)"
        ),
        "model.track.split": (
            tr: "Yan Yana Önce/Sonra (.mp4)",
            en: "Side-by-Side Before/After (.mp4)",
            de: "Vorher/Nachher Nebeneinander (.mp4)",
            es: "Lado a Lado Antes/Después (.mp4)",
            fr: "Côte à Côte Avant/Après (.mp4)",
            it: "Fianco a Fianco Prima/Dopo (.mp4)"
        ),
        "model.track.multi_track": (
            tr: "Üçlü Çok Kanallı (Ham + AI + Split)",
            en: "Triple Multi-Track (Raw + AI + Split)",
            de: "Dreifach-Spur (Roh + KI + Split)",
            es: "Triple Multipista (Bruto + IA + Split)",
            fr: "Triple Multipiste (Brut + IA + Split)",
            it: "Tripla Multitraccia (Grezzo + IA + Split)"
        ),
        "model.codec.h264": (
            tr: "H.264 Donanım (VideoToolbox)",
            en: "H.264 Hardware (VideoToolbox)",
            de: "H.264 Hardware (VideoToolbox)",
            es: "H.264 Hardware (VideoToolbox)",
            fr: "H.264 Matériel (VideoToolbox)",
            it: "H.264 Hardware (VideoToolbox)"
        ),
        "model.codec.hevc": (
            tr: "HEVC / H.265 (VideoToolbox)",
            en: "HEVC / H.265 (VideoToolbox)",
            de: "HEVC / H.265 (VideoToolbox)",
            es: "HEVC / H.265 (VideoToolbox)",
            fr: "HEVC / H.265 (VideoToolbox)",
            it: "HEVC / H.265 (VideoToolbox)"
        ),
        "model.res.720p30": (
            tr: "1280×720 • 30 FPS (Önerilen)",
            en: "1280×720 • 30 FPS (Recommended)",
            de: "1280×720 • 30 FPS (Empfohlen)",
            es: "1280×720 • 30 FPS (Recomendado)",
            fr: "1280×720 • 30 FPS (Recommandé)",
            it: "1280×720 • 30 FPS (Consigliato)"
        ),
        "model.res.1080p30": (
            tr: "1920×1080 • 30 FPS (Full HD)",
            en: "1920×1080 • 30 FPS (Full HD)",
            de: "1920×1080 • 30 FPS (Full HD)",
            es: "1920×1080 • 30 FPS (Full HD)",
            fr: "1920×1080 • 30 FPS (Full HD)",
            it: "1920×1080 • 30 FPS (Full HD)"
        ),
        "model.res.540p30": (
            tr: "960×540 • 30 FPS (Ultra Hızlı)",
            en: "960×540 • 30 FPS (Ultra Fast)",
            de: "960×540 • 30 FPS (Ultraschnell)",
            es: "960×540 • 30 FPS (Ultrarrápido)",
            fr: "960×540 • 30 FPS (Ultra Rapide)",
            it: "960×540 • 30 FPS (Ultra Veloce)"
        ),

        // MARK: - LiveSplitPreviewView
        "live.preview.tag.live_ai": (
            tr: "CANLI AI",
            en: "LIVE AI",
            de: "LIVE-KI",
            es: "IA EN VIVO",
            fr: "IA EN DIRECT",
            it: "IA DAL VIVO"
        ),
        "live.preview.tag.camera": (
            tr: "KAMERA",
            en: "CAMERA",
            de: "KAMERA",
            es: "CÁMARA",
            fr: "CAMÉRA",
            it: "CAMERA"
        ),
        "live.preview.tag.raw_camera": (
            tr: "HAM KAMERA",
            en: "RAW CAMERA",
            de: "ROHKAMERA",
            es: "CÁMARA BRUTA",
            fr: "CAMÉRA BRUTE",
            it: "CAMERA GREZZA"
        ),
        "live.preview.tag.before": (
            tr: "ÖNCE",
            en: "BEFORE",
            de: "VORHER",
            es: "ANTES",
            fr: "AVANT",
            it: "PRIMA"
        ),
        "live.preview.tag.after_ai": (
            tr: "SONRA (AI)",
            en: "AFTER (AI)",
            de: "NACHHER (KI)",
            es: "DESPUÉS (IA)",
            fr: "APRÈS (IA)",
            it: "DOPO (IA)"
        ),
        "live.preview.tag.live_camera": (
            tr: "CANLI KAMERA",
            en: "LIVE CAMERA",
            de: "LIVE-KAMERA",
            es: "CÁMARA EN VIVO",
            fr: "CAMÉRA EN DIRECT",
            it: "CAMERA LIVE"
        ),
        "live.preview.tag.recording": (
            tr: "● KAYITTA",
            en: "● REC",
            de: "● AUFN.",
            es: "● GRAB.",
            fr: "● ENR.",
            it: "● REG."
        ),
        "live.preview.hud.faces": (
            tr: "Yüz: %d",
            en: "Faces: %d",
            de: "Gesichter: %d",
            es: "Rostros: %d",
            fr: "Visages : %d",
            it: "Volti: %d"
        ),
        "live.preview.empty": (
            tr: "Sol panelden bir referans yüz seçip\n'Kamerayı Başlat' düğmesine basın",
            en: "Select a reference face on the left panel\nand click 'Start Camera'",
            de: "Wählen Sie links ein Referenzgesicht aus\nund klicken Sie auf 'Kamera starten'",
            es: "Seleccione un rostro de referencia a la izquierda\ny pulse 'Iniciar Cámara'",
            fr: "Sélectionnez un visage de référence à gauche\net cliquez sur 'Démarrer Caméra'",
            it: "Seleziona un volto di riferimento a sinistra\ne premi 'Avvia Camera'"
        ),

        // MARK: - Virtual Camera & Bridges
        "vcam.window.title": (
            tr: "LiveSwap Studio — Sanal Kamera Çıkışı",
            en: "LiveSwap Studio — Virtual Camera Output",
            de: "LiveSwap Studio — Virtuelle Kameraausgabe",
            es: "LiveSwap Studio — Salida de Cámara Virtual",
            fr: "LiveSwap Studio — Sortie Caméra Virtuelle",
            it: "LiveSwap Studio — Uscita Camera Virtuale"
        ),
        "vcam.window.hint": (
            tr: "Kamera başlatıldığında temiz AI çıkışı burada görünür",
            en: "Clean AI output appears here once the camera starts",
            de: "Saubere KI-Ausgabe erscheint hier, sobald die Kamera startet",
            es: "La salida IA limpia aparecerá aquí al iniciar la cámara",
            fr: "La sortie IA propre apparaît ici dès le démarrage de la caméra",
            it: "L'uscita IA pulita apparirà qui all'avvio della fotocamera"
        ),
        "vcam.obs.ready": (
            tr: "OBS ve Apple İmzalı Sanal Kamera Hazır",
            en: "OBS & Apple-Signed Virtual Camera Ready",
            de: "OBS & Apple-signierte virtuelle Kamera bereit",
            es: "OBS y Cámara Virtual firmada por Apple listos",
            fr: "OBS et caméra virtuelle signée Apple prêts",
            it: "OBS e Camera Virtuale firmata Apple pronti"
        ),
        "vcam.obs.installed": (
            tr: "OBS Kurulu (Pencere veya MJPEG Akışı ile Bağlan)",
            en: "OBS Installed (Connect via Window or MJPEG Stream)",
            de: "OBS installiert (Per Fenster oder MJPEG-Stream verbinden)",
            es: "OBS Instalado (Conectar por Ventana o Flujo MJPEG)",
            fr: "OBS installé (Connexion via Fenêtre ou flux MJPEG)",
            it: "OBS installato (Connetti tramite Finestra o flusso MJPEG)"
        ),
        "vcam.obs.missing": (
            tr: "OBS Bulunamadı (Temiz Çıkış Penceresi Kullanılabilir)",
            en: "OBS Not Found (Clean Output Window Available)",
            de: "OBS nicht gefunden (Sauberes Ausgabefenster verfügbar)",
            es: "OBS no encontrado (Ventana de Salida Limpia disponible)",
            fr: "OBS introuvable (Fenêtre de sortie propre disponible)",
            it: "OBS non trovato (Finestra di Uscita Pulita disponibile)"
        ),
        "vcam.obs.alert.title": (
            tr: "OBS Sanal Kamera Bağlantısı (Zoom / Meet / Discord)",
            en: "OBS Virtual Camera Connection (Zoom / Meet / Discord)",
            de: "OBS Virtuelle Kamera Verbindung (Zoom / Meet / Discord)",
            es: "Conexión de Cámara Virtual OBS (Zoom / Meet / Discord)",
            fr: "Connexion Caméra Virtuelle OBS (Zoom / Meet / Discord)",
            it: "Connessione Camera Virtuale OBS (Zoom / Meet / Discord)"
        ),
        "vcam.obs.alert.body": (
            tr: "Yerel sanal kamera akış adresi panoya kopyalandı:\n%@\n\nDurum: %@\n\nBağlantı Adımları (2 yöntemden birini seçin):\n1. Medya / Tarayıcı Kaynağı (En Temiz): OBS'de 'Tarayıcı (Browser)' veya 'Ortam Kaynağı (Media Source)' ekleyin ve panodaki URL'yi yapıştırın.\n2. Pencere Yakalama: 'Temiz Çıkış Penceresi' butonuna tıklayın ve OBS'de 'macOS Screen Capture -> Pencere Yakalama' ile sanal çıkış penceresini seçin.\n\nArdından OBS'de 'Sanal Kamerayı Başlat (Start Virtual Camera)' düğmesine basın; Zoom/Meet/Discord'da kamera olarak 'OBS Virtual Camera' seçin.",
            en: "Local virtual camera stream URL copied to clipboard:\n%@\n\nStatus: %@\n\nConnection Steps (choose either method):\n1. Media / Browser Source (Cleanest): In OBS, add a 'Browser' or 'Media Source' and paste the URL from your clipboard.\n2. Window Capture: Click 'Clean Output Window' and select the virtual camera output window in OBS via 'macOS Screen Capture -> Window Capture'.\n\nThen click 'Start Virtual Camera' in OBS and select 'OBS Virtual Camera' in Zoom/Meet/Discord.",
            de: "Lokale Stream-URL der virtuellen Kamera wurde in die Zwischenablage kopiert:\n%@\n\nStatus: %@\n\nVerbindungsschritte (eine Methode wählen):\n1. Medien- / Browser-Quelle (Am saubersten): In OBS 'Browser' oder 'Medienquelle' hinzufügen und die kopierte URL einfügen.\n2. Fensteraufnahme: Klicken Sie auf 'Sauberes Ausgabefenster' und wählen Sie es in OBS unter 'macOS Screen Capture -> Fensteraufnahme'.\n\nKlicken Sie danach in OBS auf 'Virtuelle Kamera starten' und wählen Sie in Zoom/Meet/Discord 'OBS Virtual Camera'.",
            es: "La URL del flujo de cámara virtual local se copió al portapapeles:\n%@\n\nEstado: %@\n\nPasos de conexión (elija un método):\n1. Fuente Multimedia / Navegador (Más limpia): En OBS añada 'Navegador' o 'Fuente multimedia' y pegue la URL copiada.\n2. Captura de Ventana: Pulse 'Ventana Limpia' y seleccione la ventana de salida virtual en OBS mediante 'macOS Screen Capture -> Captura de ventana'.\n\nLuego pulse 'Iniciar Cámara Virtual' en OBS y elija 'OBS Virtual Camera' en Zoom/Meet/Discord.",
            fr: "L'URL du flux caméra virtuelle local a été copiée dans le presse-papiers :\n%@\n\nStatut : %@\n\nÉtapes de connexion (choisissez une méthode) :\n1. Source Média / Navigateur (La plus propre) : Dans OBS, ajoutez une source 'Navigateur' ou 'Source média' et collez l'URL.\n2. Capture de Fenêtre : Cliquez sur 'Fenêtre Propre' puis sélectionnez la fenêtre de sortie dans OBS via 'macOS Screen Capture -> Capture de fenêtre'.\n\nCliquez ensuite sur 'Démarrer la caméra virtuelle' dans OBS et choisissez 'OBS Virtual Camera' dans Zoom/Meet/Discord.",
            it: "L'URL locale del flusso camera virtuale è stato copiato negli appunti:\n%@\n\nStato: %@\n\nPassaggi di connessione (scegli un metodo):\n1. Fonte Media / Browser (Più pulita): In OBS aggiungi 'Browser' o 'Fonte multimediale' e incolla l'URL dagli appunti.\n2. Cattura Finestra: Fai clic su 'Finestra Pulita' e seleziona la finestra di uscita virtuale in OBS tramite 'macOS Screen Capture -> Cattura finestra'.\n\nPoi premi 'Avvia Fotocamera Virtuale' in OBS e seleziona 'OBS Virtual Camera' su Zoom/Meet/Discord."
        ),
        "vcam.obs.open_studio": (
            tr: "OBS Studio'yu Aç",
            en: "Open OBS Studio",
            de: "OBS Studio öffnen",
            es: "Abrir OBS Studio",
            fr: "Ouvrir OBS Studio",
            it: "Apri OBS Studio"
        ),
        "vcam.cmio.signed": (
            tr: "CMIO: İmzalı",
            en: "CMIO: Signed",
            de: "CMIO: Signiert",
            es: "CMIO: Firmado",
            fr: "CMIO : Signé",
            it: "CMIO: Firmato"
        ),
        "vcam.cmio.obs_bridge": (
            tr: "Sanal Kamera: OBS MJPEG/Pencere Köprüsü",
            en: "Virtual Cam: OBS MJPEG/Window Bridge",
            de: "Virtuelle Kamera: OBS MJPEG/Fenster-Brücke",
            es: "Cámara Virtual: Puente OBS MJPEG/Ventana",
            fr: "Caméra Virtuelle : Pont OBS MJPEG/Fenêtre",
            it: "Camera Virtuale: Ponte OBS MJPEG/Finestra"
        ),
        "vcam.cmio.msg.signed": (
            tr: "Yerleşik CMIOExtension uzantısı imzalı ve etkinleştirilmeye hazır.",
            en: "Embedded CMIOExtension is signed and ready to activate.",
            de: "Integrierte CMIOExtension ist signiert und aktivierbar.",
            es: "La extensión CMIOExtension integrada está firmada y lista.",
            fr: "L'extension CMIOExtension intégrée est signée et prête.",
            it: "L'estensione CMIOExtension integrata è firmata e pronta."
        ),
        "vcam.cmio.msg.unsigned": (
            tr: "Ücretsiz yerel imzalama aktif: Zoom/Meet/Discord için OBS Sanal Kamera Köprüsü kullanılıyor (Apple Developer ID eklendiğinde CMIOExtension doğrudan etkinleşir).",
            en: "Free local signing active: Using OBS Virtual Camera Bridge for Zoom/Meet/Discord (CMIOExtension activates directly with Apple Developer ID).",
            de: "Kostenlose lokale Signatur aktiv: OBS Virtual Camera Bridge für Zoom/Meet/Discord (CMIOExtension wird mit Apple Developer ID direkt aktiv).",
            es: "Firma local gratuita activa: usando puente OBS Virtual Camera para Zoom/Meet/Discord (CMIOExtension se activa directamente con Apple Developer ID).",
            fr: "Signature locale gratuite active : pont OBS Virtual Camera utilisé pour Zoom/Meet/Discord (CMIOExtension s'active avec un Apple Developer ID).",
            it: "Firma locale gratuita attiva: ponte OBS Virtual Camera in uso per Zoom/Meet/Discord (CMIOExtension si attiva con Apple Developer ID)."
        ),

        // MARK: - LiveSwapMainWindow & LiveCameraWorkspaceView
        "liveswap.window.title": (
            tr: "LiveSwap Studio — %100 Yerel Canlı AI Kamera & Restyle",
            en: "LiveSwap Studio — 100% Local Live AI Camera & Restyle",
            de: "LiveSwap Studio — 100% Lokale Live-KI-Kamera & Restyle",
            es: "LiveSwap Studio — Cámara IA en Vivo 100% Local y Restyle",
            fr: "LiveSwap Studio — Caméra IA en Direct 100% Locale & Restyle",
            it: "LiveSwap Studio — Camera IA Live 100% Locale & Restyle"
        ),
        "live.btn.start_camera": (
            tr: "Kamerayı Başlat",
            en: "Start Camera",
            de: "Kamera starten",
            es: "Iniciar Cámara",
            fr: "Démarrer Caméra",
            it: "Avvia Camera"
        ),
        "live.btn.stop_camera": (
            tr: "Kamerayı Durdur",
            en: "Stop Camera",
            de: "Kamera stoppen",
            es: "Detener Cámara",
            fr: "Arrêter Caméra",
            it: "Ferma Camera"
        ),
        "live.btn.swap_on": (
            tr: "Face-Swap: Açık",
            en: "Face-Swap: On",
            de: "Face-Swap: Ein",
            es: "Face-Swap: Activo",
            fr: "Face-Swap : Activé",
            it: "Face-Swap: Attivo"
        ),
        "live.btn.swap_off": (
            tr: "Face-Swap: Kapalı",
            en: "Face-Swap: Off",
            de: "Face-Swap: Aus",
            es: "Face-Swap: Inactivo",
            fr: "Face-Swap : Désactivé",
            it: "Face-Swap: Disattivo"
        ),
        "live.seg.ai": (
            tr: "AI Çıkış",
            en: "AI Output",
            de: "KI-Bild",
            es: "Salida IA",
            fr: "Sortie IA",
            it: "Uscita IA"
        ),
        "live.seg.split": (
            tr: "Bölünmüş",
            en: "Split",
            de: "Geteilt",
            es: "Dividido",
            fr: "Divisé",
            it: "Diviso"
        ),
        "live.seg.raw": (
            tr: "Ham",
            en: "Raw",
            de: "Roh",
            es: "Bruto",
            fr: "Brut",
            it: "Grezzo"
        ),
        "live.btn.mirror_off": (
            tr: "Aynala",
            en: "Mirror",
            de: "Spiegeln",
            es: "Espejo",
            fr: "Miroir",
            it: "Specchia"
        ),
        "live.btn.mirror_on": (
            tr: "Ayna: Açık",
            en: "Mirror: On",
            de: "Spiegel: Ein",
            es: "Espejo: Sí",
            fr: "Miroir : Oui",
            it: "Specchio: Sì"
        ),
        "live.btn.record_start": (
            tr: "Kayıt Başlat",
            en: "Start Recording",
            de: "Aufnahme starten",
            es: "Grabar",
            fr: "Enregistrer",
            it: "Avvia Reg."
        ),
        "live.btn.record_stop": (
            tr: "Kaydı Durdur",
            en: "Stop Recording",
            de: "Aufnahme stoppen",
            es: "Detener Grab.",
            fr: "Arrêter Enr.",
            it: "Ferma Reg."
        ),
        "live.btn.snapshot": (
            tr: "Anlık Fotoğraf",
            en: "Snapshot",
            de: "Schnappschuss",
            es: "Captura",
            fr: "Instantané",
            it: "Istantanea"
        ),
        "live.btn.clean_window": (
            tr: "Temiz Çıkış Penceresi",
            en: "Clean Output Window",
            de: "Sauberes Ausgabefenster",
            es: "Ventana Limpia",
            fr: "Fenêtre Propre",
            it: "Finestra Pulita"
        ),
        "live.btn.obs_cam": (
            tr: "OBS Sanal Kamera",
            en: "OBS Virtual Cam",
            de: "OBS Virt. Kamera",
            es: "Cám. Virtual OBS",
            fr: "Caméra Virt. OBS",
            it: "Camera Virt. OBS"
        ),
        "live.btn.refresh_devices": (
            tr: "Cihazları Yenile",
            en: "Refresh Devices",
            de: "Geräte aktualisieren",
            es: "Actualizar Dispositivos",
            fr: "Actualiser Périphériques",
            it: "Aggiorna Dispositivi"
        ),
        "live.btn.add_ref": (
            tr: "Referans Yüz Ekle (Sürükle / Seç)",
            en: "Add Reference Face (Drop / Pick)",
            de: "Referenzgesicht hinzufügen",
            es: "Añadir Rostro (Soltar / Elegir)",
            fr: "Ajouter Visage (Glisser / Choisir)",
            it: "Aggiungi Volto (Trascina / Scegli)"
        ),
        "live.sec.camera_audio": (
            tr: "1. Kamera ve Ses",
            en: "1. Camera & Audio",
            de: "1. Kamera & Audio",
            es: "1. Cámara y Audio",
            fr: "1. Caméra et Audio",
            it: "1. Camera e Audio"
        ),
        "live.lbl.camera": (
            tr: "Kamera",
            en: "Camera",
            de: "Kamera",
            es: "Cámara",
            fr: "Caméra",
            it: "Camera"
        ),
        "live.lbl.microphone": (
            tr: "Mikrofon",
            en: "Microphone",
            de: "Mikrofon",
            es: "Micrófono",
            fr: "Microphone",
            it: "Microfono"
        ),
        "live.lbl.resolution": (
            tr: "Çözünürlük",
            en: "Resolution",
            de: "Auflösung",
            es: "Resolución",
            fr: "Résolution",
            it: "Risoluzione"
        ),
        "live.sec.ref_library": (
            tr: "2. Referans Yüz Kütüphanesi",
            en: "2. Reference Face Library",
            de: "2. Referenzgesicht-Bibliothek",
            es: "2. Biblioteca de Rostros",
            fr: "2. Bibliothèque de Visages",
            it: "2. Libreria Volti di Riferimento"
        ),
        "live.lbl.ref_count": (
            tr: "%d kayıtlı referans yüz",
            en: "%d saved reference faces",
            de: "%d gespeicherte Referenzgesichter",
            es: "%d rostros de referencia",
            fr: "%d visages de référence enregistrés",
            it: "%d volti di riferimento salvati"
        ),
        "live.lbl.ref_empty": (
            tr: "Henüz kayıtlı yüz yok. Bir yüz fotoğrafı sürükleyip bırakın veya yukarıdan ekleyin.",
            en: "No saved faces yet. Drag & drop a face photo or add one above.",
            de: "Noch keine Gesichter gespeichert. Foto per Drag & Drop oder oben hinzufügen.",
            es: "Sin rostros guardados. Arrastre una foto o añádala arriba.",
            fr: "Aucun visage enregistré. Glissez une photo ou ajoutez-en une ci-dessus.",
            it: "Nessun volto salvato. Trascina una foto o aggiungine una sopra."
        ),
        "live.sec.recordings": (
            tr: "Son Canlı Kayıtlar",
            en: "Recent Live Recordings",
            de: "Letzte Live-Aufnahmen",
            es: "Grabaciones Recientes",
            fr: "Enregistrements Récents",
            it: "Registrazioni Recenti"
        ),
        "live.lbl.recordings_empty": (
            tr: "Henüz kayıt yok (~/Movies/LiveSwapStudio).",
            en: "No recordings yet (~/Movies/LiveSwapStudio).",
            de: "Noch keine Aufnahmen (~/Movies/LiveSwapStudio).",
            es: "Sin grabaciones aún (~/Movies/LiveSwapStudio).",
            fr: "Aucun enregistrement (~/Movies/LiveSwapStudio).",
            it: "Nessuna registrazione (~/Movies/LiveSwapStudio)."
        ),
        "live.sec.preset": (
            tr: "1. Hız / Kalite Profili",
            en: "1. Speed / Quality Profile",
            de: "1. Tempo- / Qualitätsprofil",
            es: "1. Perfil Velocidad / Calidad",
            fr: "1. Profil Vitesse / Qualité",
            it: "1. Profilo Velocità / Qualità"
        ),
        "live.lbl.preset": (
            tr: "Profil",
            en: "Profile",
            de: "Profil",
            es: "Perfil",
            fr: "Profil",
            it: "Profilo"
        ),
        "live.sec.engine": (
            tr: "2. Canlı Face-Swap Motoru",
            en: "2. Live Face-Swap Engine",
            de: "2. Live Face-Swap-Engine",
            es: "2. Motor Face-Swap en Vivo",
            fr: "2. Moteur Face-Swap Live",
            it: "2. Motore Face-Swap Live"
        ),
        "live.lbl.swapper": (
            tr: "Swap Motoru",
            en: "Swap Engine",
            de: "Swap-Engine",
            es: "Motor Swap",
            fr: "Moteur Swap",
            it: "Motore Swap"
        ),
        "live.lbl.detector": (
            tr: "Dedektör",
            en: "Detector",
            de: "Detektor",
            es: "Detector",
            fr: "Détecteur",
            it: "Rilevatore"
        ),
        "live.lbl.pixel_boost": (
            tr: "Pixel Boost",
            en: "Pixel Boost",
            de: "Pixel Boost",
            es: "Pixel Boost",
            fr: "Pixel Boost",
            it: "Pixel Boost"
        ),
        "live.lbl.identity": (
            tr: "Kimlik Gücü",
            en: "Identity Strength",
            de: "Identitätsstärke",
            es: "Fuerza Identidad",
            fr: "Force d'Identité",
            it: "Forza Identità"
        ),
        "live.sw.landmarker68": (
            tr: "68→5 Hassas Landmark",
            en: "68→5 Precise Landmarks",
            de: "68→5 Präzise Landmarks",
            es: "Puntos 68→5 Precisos",
            fr: "Repères 68→5 Précis",
            it: "Landmark Precisi 68→5"
        ),
        "live.sw.swap_all": (
            tr: "Tüm Yüzleri Değiştir",
            en: "Swap All Faces",
            de: "Alle Gesichter tauschen",
            es: "Cambiar Todos los Rostros",
            fr: "Remplacer Tous Visages",
            it: "Sostituisci Tutti i Volti"
        ),
        "live.sec.mask_color": (
            tr: "3. Maske, Oklüzyon & Renk",
            en: "3. Mask, Occlusion & Color",
            de: "3. Maske, Verdeckung & Farbe",
            es: "3. Máscara, Oclusión y Color",
            fr: "3. Masque, Occlusion & Couleur",
            it: "3. Maschera, Occlusione & Colore"
        ),
        "live.sw.bisenet": (
            tr: "BiSeNet Yüz Maskesi",
            en: "BiSeNet Face Mask",
            de: "BiSeNet Gesichtsmaske",
            es: "Máscara Facial BiSeNet",
            fr: "Masque Facial BiSeNet",
            it: "Maschera Facciale BiSeNet"
        ),
        "live.lbl.bisenet_model": (
            tr: "BiSeNet Modeli",
            en: "BiSeNet Model",
            de: "BiSeNet-Modell",
            es: "Modelo BiSeNet",
            fr: "Modèle BiSeNet",
            it: "Modello BiSeNet"
        ),
        "live.lbl.xseg": (
            tr: "Oklüzyon (XSeg)",
            en: "Occlusion (XSeg)",
            de: "Verdeckung (XSeg)",
            es: "Oclusión (XSeg)",
            fr: "Occlusion (XSeg)",
            it: "Occlusione (XSeg)"
        ),
        "live.sw.glasses": (
            tr: "Gözlüğü Koru",
            en: "Preserve Glasses",
            de: "Brille erhalten",
            es: "Preservar Gafas",
            fr: "Préserver Lunettes",
            it: "Preserva Occhiali"
        ),
        "live.sw.eyes": (
            tr: "Gözleri Koru",
            en: "Preserve Eyes",
            de: "Augen erhalten",
            es: "Preservar Ojos",
            fr: "Préserver Yeux",
            it: "Preserva Occhi"
        ),
        "live.sw.mouth": (
            tr: "Ağzı Koru",
            en: "Preserve Mouth",
            de: "Mund erhalten",
            es: "Preservar Boca",
            fr: "Préserver Bouche",
            it: "Preserva Bocca"
        ),
        "live.sw.lab": (
            tr: "Cilt LAB Renk Uyumu",
            en: "Skin LAB Color Match",
            de: "Haut-LAB-Farbabgleich",
            es: "Ajuste Color LAB Piel",
            fr: "Accord Couleur LAB Peau",
            it: "Adattamento Colore LAB"
        ),
        "live.lbl.lab_strength": (
            tr: "Renk Uyumu Gücü",
            en: "Color Match",
            de: "Farbabgleich",
            es: "Intensidad Color",
            fr: "Force Couleur",
            it: "Intensità Colore"
        ),
        "live.sw.poisson": (
            tr: "Poisson Harmanlama (Doğal Işık)",
            en: "Poisson Blending (Natural Light)",
            de: "Poisson-Blending (Nat. Licht)",
            es: "Fusión Poisson (Luz Natural)",
            fr: "Fusion Poisson (Lumière Nat.)",
            it: "Fusione Poisson (Luce Nat.)"
        ),
        "live.lbl.sharpen": (
            tr: "Keskinleştirme",
            en: "Sharpening",
            de: "Schärfen",
            es: "Nitidez",
            fr: "Netteté",
            it: "Nitidezza"
        ),
        "live.sw.temporal": (
            tr: "One-Euro Stabilizasyon",
            en: "One-Euro Stabilization",
            de: "One-Euro-Stabilisierung",
            es: "Estabilización One-Euro",
            fr: "Stabilisation One-Euro",
            it: "Stabilizzazione One-Euro"
        ),
        "live.lbl.restorer": (
            tr: "Hızlı Restorasyon",
            en: "Fast Restorer",
            de: "Schnelle Restaurierung",
            es: "Restaurador Rápido",
            fr: "Restaurateur Rapide",
            it: "Restauro Veloce"
        ),
        "live.sec.restyle": (
            tr: "4. Yerel Stil Transferi (Restyle)",
            en: "4. Local Style Transfer (Restyle)",
            de: "4. Lokaler Stiltransfer (Restyle)",
            es: "4. Transferencia de Estilo (Restyle)",
            fr: "4. Transfert de Style (Restyle)",
            it: "4. Trasferimento Stile (Restyle)"
        ),
        "live.lbl.restyle": (
            tr: "Canlı Stil",
            en: "Live Style",
            de: "Live-Stil",
            es: "Estilo en Vivo",
            fr: "Style en Direct",
            it: "Stile Live"
        ),
        "live.lbl.restyle_intensity": (
            tr: "Stil Yoğunluğu",
            en: "Style Intensity",
            de: "Stilintensität",
            es: "Intensidad Estilo",
            fr: "Intensité du Style",
            it: "Intensità Stile"
        ),
        "live.sec.vcam_record": (
            tr: "5. Sanal Kamera & Kayıt",
            en: "5. Virtual Camera & Recording",
            de: "5. Virtuelle Kamera & Aufnahme",
            es: "5. Cámara Virtual y Grabación",
            fr: "5. Caméra Virtuelle & Enreg.",
            it: "5. Camera Virtuale & Reg."
        ),
        "live.lbl.track_mode": (
            tr: "Kayıt Kanalı",
            en: "Record Track",
            de: "Aufnahmespur",
            es: "Pista Grabación",
            fr: "Piste d'Enreg.",
            it: "Traccia Reg."
        ),
        "live.lbl.codec": (
            tr: "Video Kodlayıcı",
            en: "Video Encoder",
            de: "Video-Encoder",
            es: "Codificador",
            fr: "Encodeur Vidéo",
            it: "Codificatore"
        ),
        "live.sw.record_audio": (
            tr: "Mikrofon Sesi Kaydet",
            en: "Record Microphone Audio",
            de: "Mikrofon-Audio aufnehmen",
            es: "Grabar Audio del Micrófono",
            fr: "Enregistrer Audio Micro",
            it: "Registra Audio Microfono"
        ),
        "live.status.checking_obs": (
            tr: "OBS durumu denetleniyor...",
            en: "Checking OBS status...",
            de: "OBS-Status wird geprüft...",
            es: "Comprobando estado de OBS...",
            fr: "Vérification du statut OBS...",
            it: "Controllo stato OBS..."
        ),
        "live.status.ready": (
            tr: "Hazır — Apple Silicon CoreML + Yerel Restyle + VideoToolbox",
            en: "Ready — Apple Silicon CoreML + Local Restyle + VideoToolbox",
            de: "Bereit — Apple Silicon CoreML + Lokales Restyle + VideoToolbox",
            es: "Listo — Apple Silicon CoreML + Restyle Local + VideoToolbox",
            fr: "Prêt — Apple Silicon CoreML + Restyle Local + VideoToolbox",
            it: "Pronto — Apple Silicon CoreML + Restyle Locale + VideoToolbox"
        ),
        "live.status.connecting": (
            tr: "Canlı AI motoru bağlanıyor...",
            en: "Connecting to Live AI engine...",
            de: "Verbindung zur Live-KI-Engine...",
            es: "Conectando con el motor IA en vivo...",
            fr: "Connexion au moteur IA en direct...",
            it: "Connessione al motore IA live..."
        ),
        "live.status.ready_active": (
            tr: "Canlı AI Motoru Hazır • Aktif Yüz: %@",
            en: "Live AI Engine Ready • Active Face: %@",
            de: "Live-KI-Engine bereit • Aktives Gesicht: %@",
            es: "Motor IA en Vivo listo • Rostro activo: %@",
            fr: "Moteur IA Live prêt • Visage actif : %@",
            it: "Motore IA Live pronto • Volto attivo: %@"
        ),
        "live.status.ready_port": (
            tr: "Canlı AI Motoru Hazır (Port %d) • Referans yüz seçin",
            en: "Live AI Engine Ready (Port %d) • Select a reference face",
            de: "Live-KI-Engine bereit (Port %d) • Referenzgesicht wählen",
            es: "Motor IA en Vivo listo (Puerto %d) • Elija un rostro",
            fr: "Moteur IA Live prêt (Port %d) • Choisissez un visage",
            it: "Motore IA Live pronto (Porta %d) • Seleziona un volto"
        ),
        "live.status.engine_error": (
            tr: "Motor / Kimlik Hatası: %@",
            en: "Engine / Identity Error: %@",
            de: "Engine- / Identitätsfehler: %@",
            es: "Error de Motor / Identidad: %@",
            fr: "Erreur Moteur / Identité : %@",
            it: "Errore Motore / Identità: %@"
        ),
        "live.status.no_ref_warning": (
            tr: "Uyarı: Referans yüz seçilmediği için ham kamera gösteriliyor.",
            en: "Warning: Showing raw camera because no reference face is selected.",
            de: "Hinweis: Rohkamera wird angezeigt (kein Referenzgesicht gewählt).",
            es: "Aviso: Mostrando cámara bruta porque no hay rostro de referencia.",
            fr: "Attention : caméra brute affichée (aucun visage sélectionné).",
            it: "Avviso: fotocamera grezza attiva (nessun volto selezionato)."
        ),
        "live.status.streaming_metrics": (
            tr: "Aktif Yüz: %@ • Değiştirilen Yüz: %d • %.1f FPS (%.0f ms)",
            en: "Active Face: %@ • Swapped Faces: %d • %.1f FPS (%.0f ms)",
            de: "Aktives Gesicht: %@ • Getauscht: %d • %.1f FPS (%.0f ms)",
            es: "Rostro Activo: %@ • Cambiados: %d • %.1f FPS (%.0f ms)",
            fr: "Visage Actif : %@ • Échangés : %d • %.1f FPS (%.0f ms)",
            it: "Volto Attivo: %@ • Sostituiti: %d • %.1f FPS (%.0f ms)"
        ),
        "live.status.no_camera": (
            tr: "Kamera bulunamadı",
            en: "No camera found",
            de: "Keine Kamera gefunden",
            es: "No se encontró cámara",
            fr: "Aucune caméra détectée",
            it: "Nessuna fotocamera trovata"
        ),
        "live.status.no_mic": (
            tr: "Mikrofon bulunamadı",
            en: "No microphone found",
            de: "Kein Mikrofon gefunden",
            es: "No se encontró micrófono",
            fr: "Aucun microphone détecté",
            it: "Nessun microfono trovato"
        ),
        "live.panel.add_ref_title": (
            tr: "Referans Yüz Fotoğrafları Seç (Çoklu Açı Desteklenir)",
            en: "Select Reference Face Photos (Multi-Angle Supported)",
            de: "Referenzgesicht-Fotos wählen (Mehrere Winkel unterstützt)",
            es: "Seleccionar Fotos de Referencia (Multiángulo)",
            fr: "Choisir des Photos de Référence (Multi-Angles)",
            it: "Seleziona Foto Volto di Riferimento (Multi-Angolo)"
        ),
        "live.lbl.new_identity": (
            tr: "Yeni Kimlik",
            en: "New Identity",
            de: "Neue Identität",
            es: "Nueva Identidad",
            fr: "Nouvelle Identité",
            it: "Nuova Identità"
        ),
        "live.status.ref_added": (
            tr: "Referans eklendi: %@",
            en: "Reference added: %@",
            de: "Referenz hinzugefügt: %@",
            es: "Referencia añadida: %@",
            fr: "Référence ajoutée : %@",
            it: "Riferimento aggiunto: %@"
        ),
        "live.status.ref_add_error": (
            tr: "Referans eklenemedi: %@",
            en: "Could not add reference: %@",
            de: "Referenz konnte nicht hinzugefügt werden: %@",
            es: "No se pudo añadir referencia: %@",
            fr: "Impossible d'ajouter la référence : %@",
            it: "Impossibile aggiungere il riferimento: %@"
        ),
        "live.status.camera_stopped": (
            tr: "Kamera akışı durduruldu.",
            en: "Camera stream stopped.",
            de: "Kamerastream gestoppt.",
            es: "Flujo de cámara detenido.",
            fr: "Flux caméra arrêté.",
            it: "Flusso fotocamera interrotto."
        ),
        "live.status.camera_denied": (
            tr: "Kamera izni reddedildi — Sistem Ayarları -> Gizlilik -> Kamera'dan izin verin.",
            en: "Camera permission denied — Allow access in System Settings -> Privacy -> Camera.",
            de: "Kamerazugriff verweigert — Bitte in Systemeinstellungen -> Datenschutz -> Kamera erlauben.",
            es: "Permiso de cámara denegado — Actívelo en Ajustes del Sistema -> Privacidad -> Cámara.",
            fr: "Accès caméra refusé — Autorisez-le dans Réglages Système -> Confidentialité -> Caméra.",
            it: "Permesso fotocamera negato — Consenti in Impostazioni di Sistema -> Privacy -> Fotocamera."
        ),
        "live.status.camera_active": (
            tr: "Canlı akış aktif (%d×%d • %@).",
            en: "Live stream active (%d×%d • %@).",
            de: "Live-Stream aktiv (%d×%d • %@).",
            es: "Transmisión en vivo activa (%d×%d • %@).",
            fr: "Flux en direct actif (%d×%d • %@).",
            it: "Flusso live attivo (%d×%d • %@)."
        ),
        "live.status.camera_start_error": (
            tr: "Kamera başlatılamadı: %@",
            en: "Could not start camera: %@",
            de: "Kamera konnte nicht gestartet werden: %@",
            es: "No se pudo iniciar la cámara: %@",
            fr: "Impossible de démarrer la caméra : %@",
            it: "Impossibile avviare la fotocamera: %@"
        ),
        "live.status.recording_done": (
            tr: "Kayıt tamamlandı (%.1f sn): %@",
            en: "Recording saved (%.1f s): %@",
            de: "Aufnahme gespeichert (%.1f s): %@",
            es: "Grabación guardada (%.1f s): %@",
            fr: "Enregistrement terminé (%.1f s) : %@",
            it: "Registrazione completata (%.1f s): %@"
        ),
        "live.status.recording_started": (
            tr: "VideoToolbox kaydı başladı: %@",
            en: "VideoToolbox recording started: %@",
            de: "VideoToolbox-Aufnahme gestartet: %@",
            es: "Grabación VideoToolbox iniciada: %@",
            fr: "Enregistrement VideoToolbox démarré : %@",
            it: "Registrazione VideoToolbox avviata: %@"
        ),
        "live.status.recording_error": (
            tr: "Kayıt başlatılamadı: %@",
            en: "Could not start recording: %@",
            de: "Aufnahme konnte nicht gestartet werden: %@",
            es: "No se pudo iniciar la grabación: %@",
            fr: "Impossible de démarrer l'enregistrement : %@",
            it: "Impossibile avviare la registrazione: %@"
        ),
        "live.status.snapshot_need_camera": (
            tr: "Anlık fotoğraf için önce kamerayı başlatın.",
            en: "Start the camera before taking a snapshot.",
            de: "Starten Sie zuerst die Kamera für einen Schnappschuss.",
            es: "Inicie la cámara antes de tomar una captura.",
            fr: "Démarrez la caméra avant de prendre un instantané.",
            it: "Avvia la fotocamera prima di scattare un'istantanea."
        ),
        "live.status.snapshot_saved": (
            tr: "Anlık fotoğraf kaydedildi: %@",
            en: "Snapshot saved: %@",
            de: "Schnappschuss gespeichert: %@",
            es: "Captura guardada: %@",
            fr: "Instantané enregistré : %@",
            it: "Istantanea salvata: %@"
        ),
        "live.status.snapshot_error": (
            tr: "Fotoğraf kaydedilemedi: %@",
            en: "Could not save snapshot: %@",
            de: "Schnappschuss konnte nicht gespeichert werden: %@",
            es: "No se pudo guardar la captura: %@",
            fr: "Impossible d'enregistrer l'instantané : %@",
            it: "Impossibile salvare l'istantanea: %@"
        ),
        "live.status.config_updated": (
            tr: "Ayar güncellendi • Aktif Yüz: %@ (%@)",
            en: "Settings updated • Active Face: %@ (%@)",
            de: "Einstellung aktualisiert • Aktives Gesicht: %@ (%@)",
            es: "Ajustes actualizados • Rostro activo: %@ (%@)",
            fr: "Paramètres mis à jour • Visage actif : %@ (%@)",
            it: "Impostazioni aggiornate • Volto attivo: %@ (%@)"
        ),
        "live.status.config_error": (
            tr: "Ayar/Yüz yükleme hatası: %@",
            en: "Settings/Face load error: %@",
            de: "Einstellungs-/Gesichtsfehler: %@",
            es: "Error de carga de ajuste/rostro: %@",
            fr: "Erreur de chargement réglage/visage : %@",
            it: "Errore caricamento impostazioni/volto: %@"
        ),
        "live.status.ref_switched": (
            tr: "Aktif yüz değiştirildi: %@",
            en: "Active face switched: %@",
            de: "Aktives Gesicht gewechselt: %@",
            es: "Rostro activo cambiado: %@",
            fr: "Visage actif changé : %@",
            it: "Volto attivo cambiato: %@"
        ),
        "live.ref.card_sub_active": (
            tr: "%d açı • Aktif Yüz",
            en: "%d angles • Active Face",
            de: "%d Winkel • Aktives Gesicht",
            es: "%d ángulos • Rostro Activo",
            fr: "%d angles • Visage Actif",
            it: "%d angolazioni • Volto Attivo"
        ),
        "live.ref.card_sub_click": (
            tr: "%d açı • Seçmek için tıkla",
            en: "%d angles • Click to select",
            de: "%d Winkel • Klicken zum Wählen",
            es: "%d ángulos • Clic para elegir",
            fr: "%d angles • Cliquer pour choisir",
            it: "%d angolazioni • Clicca per scegliere"
        ),
        "live.ref.btn_active": (
            tr: "Aktif",
            en: "Active",
            de: "Aktiv",
            es: "Activo",
            fr: "Actif",
            it: "Attivo"
        ),
        "live.ref.btn_select": (
            tr: "Seç",
            en: "Use",
            de: "Wählen",
            es: "Usar",
            fr: "Choisir",
            it: "Usa"
        ),
        "live.ref.btn_delete": (
            tr: "Sil",
            en: "Del",
            de: "Entf",
            es: "Elim",
            fr: "Suppr",
            it: "Elim"
        ),

        // MARK: - Live Options
        "live.opt.swapper.simswap_512": (
            tr: "SimSwap 512 (Dengeli Net)",
            en: "SimSwap 512 (Balanced Sharp)",
            de: "SimSwap 512 (Ausgewogen Scharf)",
            es: "SimSwap 512 (Equilibrado Nítido)",
            fr: "SimSwap 512 (Équilibré Net)",
            it: "SimSwap 512 (Bilanciato Nitido)"
        ),
        "live.opt.swapper.inswapper_128": (
            tr: "InSwapper 128 (En Hızlı)",
            en: "InSwapper 128 (Fastest)",
            de: "InSwapper 128 (Am schnellsten)",
            es: "InSwapper 128 (Más rápido)",
            fr: "InSwapper 128 (Plus rapide)",
            it: "InSwapper 128 (Più veloce)"
        ),
        "live.opt.swapper.ghost_1_256": (
            tr: "Ghost 1 (Doğal Işık)",
            en: "Ghost 1 (Natural Lighting)",
            de: "Ghost 1 (Natürliches Licht)",
            es: "Ghost 1 (Luz Natural)",
            fr: "Ghost 1 (Lumière Naturelle)",
            it: "Ghost 1 (Luce Naturale)"
        ),
        "live.opt.swapper.hyperswap_1a_256": (
            tr: "HyperSwap 1A (Doğal)",
            en: "HyperSwap 1A (Natural)",
            de: "HyperSwap 1A (Natürlich)",
            es: "HyperSwap 1A (Natural)",
            fr: "HyperSwap 1A (Naturel)",
            it: "HyperSwap 1A (Naturale)"
        ),
        "live.opt.swapper.hyperswap_1b_256": (
            tr: "HyperSwap 1B (Kimlik)",
            en: "HyperSwap 1B (Identity)",
            de: "HyperSwap 1B (Identität)",
            es: "HyperSwap 1B (Identidad)",
            fr: "HyperSwap 1B (Identité)",
            it: "HyperSwap 1B (Identità)"
        ),
        "live.opt.swapper.hyperswap_1c_256": (
            tr: "HyperSwap 1C (Dengeli)",
            en: "HyperSwap 1C (Balanced)",
            de: "HyperSwap 1C (Ausgewogen)",
            es: "HyperSwap 1C (Equilibrado)",
            fr: "HyperSwap 1C (Équilibré)",
            it: "HyperSwap 1C (Bilanciato)"
        ),
        "live.opt.swapper.alphaface_256": (
            tr: "AlphaFace 256 (Zor Açı)",
            en: "AlphaFace 256 (Hard Angles)",
            de: "AlphaFace 256 (Starke Winkel)",
            es: "AlphaFace 256 (Ángulos Difíciles)",
            fr: "AlphaFace 256 (Angles Difficiles)",
            it: "AlphaFace 256 (Angoli Difficili)"
        ),
        "live.opt.swapper.uniface_256": (
            tr: "UniFace 256 (FFHQ)",
            en: "UniFace 256 (FFHQ)",
            de: "UniFace 256 (FFHQ)",
            es: "UniFace 256 (FFHQ)",
            fr: "UniFace 256 (FFHQ)",
            it: "UniFace 256 (FFHQ)"
        ),
        "live.opt.detector.yunet": (
            tr: "YuNet (Canlı Hızlı)",
            en: "YuNet (Live Fast)",
            de: "YuNet (Live Schnell)",
            es: "YuNet (Rápido en Vivo)",
            fr: "YuNet (Direct Rapide)",
            it: "YuNet (Live Veloce)"
        ),
        "live.opt.detector.buffalo_l": (
            tr: "Buffalo-L / SCRFD (En Doğru)",
            en: "Buffalo-L / SCRFD (Most Accurate)",
            de: "Buffalo-L / SCRFD (Präziseste)",
            es: "Buffalo-L / SCRFD (Más Preciso)",
            fr: "Buffalo-L / SCRFD (Plus Précis)",
            it: "Buffalo-L / SCRFD (Più Accurato)"
        ),
        "live.opt.boost.1x": (
            tr: "1× Model Boyutu (Canlı Önerilen)",
            en: "1× Model Size (Live Recommended)",
            de: "1× Modellgröße (Live Empfohlen)",
            es: "1× Tamaño Modelo (Rec. en Vivo)",
            fr: "1× Taille Modèle (Rec. en Direct)",
            it: "1× Dim. Modello (Cons. Live)"
        ),
        "live.opt.boost.512x512": (
            tr: "512×512 (Pixel Boost)",
            en: "512×512 (Pixel Boost)",
            de: "512×512 (Pixel Boost)",
            es: "512×512 (Pixel Boost)",
            fr: "512×512 (Pixel Boost)",
            it: "512×512 (Pixel Boost)"
        ),
        "live.opt.bisenet.18": (
            tr: "BiSeNet-18 (Hızlı)",
            en: "BiSeNet-18 (Fast)",
            de: "BiSeNet-18 (Schnell)",
            es: "BiSeNet-18 (Rápido)",
            fr: "BiSeNet-18 (Rapide)",
            it: "BiSeNet-18 (Veloce)"
        ),
        "live.opt.bisenet.34": (
            tr: "BiSeNet-34 (Hassas)",
            en: "BiSeNet-34 (Precise)",
            de: "BiSeNet-34 (Präzise)",
            es: "BiSeNet-34 (Preciso)",
            fr: "BiSeNet-34 (Précis)",
            it: "BiSeNet-34 (Preciso)"
        ),
        "live.opt.xseg.none": (
            tr: "Kapalı (Hız Modu)",
            en: "Off (Speed Mode)",
            de: "Aus (Tempo-Modus)",
            es: "Desactivado (Modo Velocidad)",
            fr: "Désactivé (Mode Vitesse)",
            it: "Disattivo (Modalità Veloce)"
        ),
        "live.opt.xseg.1": (
            tr: "XSeg v1 (El/Saç Oklüzyonu)",
            en: "XSeg v1 (Hand/Hair Occlusion)",
            de: "XSeg v1 (Hand-/Haar-Verdeckung)",
            es: "XSeg v1 (Oclusión Mano/Pelo)",
            fr: "XSeg v1 (Occlusion Main/Cheveux)",
            it: "XSeg v1 (Occlusione Mano/Capelli)"
        ),
        "live.opt.restorer.none": (
            tr: "Kapalı (Önerilen Canlı)",
            en: "Off (Live Recommended)",
            de: "Aus (Live Empfohlen)",
            es: "Desactivado (Rec. en Vivo)",
            fr: "Désactivé (Rec. en Direct)",
            it: "Disattivo (Consigliato Live)"
        ),
        "live.opt.restorer.gfpgan": (
            tr: "GFPGAN v1.4 (CoreML Hızlı)",
            en: "GFPGAN v1.4 (CoreML Fast)",
            de: "GFPGAN v1.4 (CoreML Schnell)",
            es: "GFPGAN v1.4 (CoreML Rápido)",
            fr: "GFPGAN v1.4 (CoreML Rapide)",
            it: "GFPGAN v1.4 (CoreML Veloce)"
        ),
        "live.opt.restorer.gpen512": (
            tr: "GPEN-BFR 512 (CoreML)",
            en: "GPEN-BFR 512 (CoreML)",
            de: "GPEN-BFR 512 (CoreML)",
            es: "GPEN-BFR 512 (CoreML)",
            fr: "GPEN-BFR 512 (CoreML)",
            it: "GPEN-BFR 512 (CoreML)"
        ),
        "live.opt.restyle.none": (
            tr: "Kapalı (Doğal)",
            en: "Off (Natural)",
            de: "Aus (Natürlich)",
            es: "Desactivado (Natural)",
            fr: "Désactivé (Naturel)",
            it: "Disattivo (Naturale)"
        ),
        "live.opt.restyle.cinematic": (
            tr: "Sinematik • Teal & Orange",
            en: "Cinematic • Teal & Orange",
            de: "Kino • Teal & Orange",
            es: "Cinematográfico • Teal & Orange",
            fr: "Cinématique • Teal & Orange",
            it: "Cinematografico • Teal & Orange"
        ),
        "live.opt.restyle.anime": (
            tr: "Anime / Çizgi Film",
            en: "Anime / Cartoon",
            de: "Anime / Cartoon",
            es: "Anime / Dibujos",
            fr: "Anime / Dessin Animé",
            it: "Anime / Cartone"
        ),
        "live.opt.restyle.cyberpunk": (
            tr: "Neon Cyberpunk",
            en: "Neon Cyberpunk",
            de: "Neon Cyberpunk",
            es: "Neon Cyberpunk",
            fr: "Neon Cyberpunk",
            it: "Neon Cyberpunk"
        ),
        "live.opt.restyle.noir": (
            tr: "Film Noir (Siyah-Beyaz)",
            en: "Film Noir (B&W)",
            de: "Film Noir (Schwarz-Weiß)",
            es: "Cine Negro (B/N)",
            fr: "Film Noir (N&B)",
            it: "Film Noir (B/N)"
        ),
        "live.opt.restyle.oil_paint": (
            tr: "Yağlı Boya",
            en: "Oil Painting",
            de: "Ölgemälde",
            es: "Pintura al Óleo",
            fr: "Peinture à l'Huile",
            it: "Pittura a Olio"
        ),
        "live.opt.restyle.studio_portrait": (
            tr: "Stüdyo Portre",
            en: "Studio Portrait",
            de: "Studio-Porträt",
            es: "Retrato de Estudio",
            fr: "Portrait Studio",
            it: "Ritratto da Studio"
        ),
        "live.opt.restyle.vintage_35mm": (
            tr: "35mm Retro Film",
            en: "35mm Retro Film",
            de: "35mm Retro-Film",
            es: "Película Retro 35mm",
            fr: "Pellicule Rétro 35mm",
            it: "Pellicola Retro 35mm"
        ),
        "live.opt.restyle.sketch": (
            tr: "Karakalem Eskiz",
            en: "Pencil Sketch",
            de: "Bleistiftskizze",
            es: "Boceto a Lápiz",
            fr: "Esquisse Crayon",
            it: "Schizzo a Matita"
        ),

        // MARK: - FaceForge Studio Main Window & Split View
        "studio.window.title": (
            tr: "FaceForge Studio — Apple Silicon AI Video Face-Swap",
            en: "FaceForge Studio — Apple Silicon AI Video Face-Swap",
            de: "FaceForge Studio — Apple Silicon KI-Video Face-Swap",
            es: "FaceForge Studio — Face-Swap de Video IA en Apple Silicon",
            fr: "FaceForge Studio — Face-Swap Vidéo IA sur Apple Silicon",
            it: "FaceForge Studio — Face-Swap Video IA su Apple Silicon"
        ),
        "studio.split.before": (
            tr: "ÖNCE",
            en: "BEFORE",
            de: "VORHER",
            es: "ANTES",
            fr: "AVANT",
            it: "PRIMA"
        ),
        "studio.split.after": (
            tr: "SONRA",
            en: "AFTER",
            de: "NACHHER",
            es: "DESPUÉS",
            fr: "APRÈS",
            it: "DOPO"
        ),
        "studio.split.original": (
            tr: "ORİJİNAL KARE",
            en: "ORIGINAL FRAME",
            de: "ORIGINALBILD",
            es: "FOTOGRAMA ORIGINAL",
            fr: "IMAGE ORIGINALE",
            it: "FOTOGRAMMA ORIGINALE"
        ),
        "studio.split.empty": (
            tr: "Sol panelden video ve kaynak fotoğraf seçip\n'Bu Kareyi Önizle' düğmesine tıklayın",
            en: "Select a video and source photo on the left\nand click 'Preview Frame'",
            de: "Wählen Sie links ein Video und Quellfoto aus\nund klicken Sie auf 'Vorschau'",
            es: "Seleccione un video y foto de origen a la izquierda\ny pulse 'Previsualizar Fotograma'",
            fr: "Sélectionnez une vidéo et une photo source à gauche\net cliquez sur 'Aperçu'",
            it: "Seleziona un video e una foto sorgente a sinistra\ne premi 'Anteprima Fotogramma'"
        ),
        "studio.status.booting": (
            tr: "AI Motoru Başlatılıyor...",
            en: "Starting AI Engine...",
            de: "KI-Engine wird gestartet...",
            es: "Iniciando Motor IA...",
            fr: "Démarrage du moteur IA...",
            it: "Avvio Motore IA..."
        ),
        "studio.status.ready": (
            tr: "AI Motoru Hazır (Port %d • CoreML + MPS)",
            en: "AI Engine Ready (Port %d • CoreML + MPS)",
            de: "KI-Engine bereit (Port %d • CoreML + MPS)",
            es: "Motor IA Listo (Puerto %d • CoreML + MPS)",
            fr: "Moteur IA Prêt (Port %d • CoreML + MPS)",
            it: "Motore IA Pronto (Porta %d • CoreML + MPS)"
        ),
        "studio.status.error": (
            tr: "Motor Hatası: %@",
            en: "Engine Error: %@",
            de: "Engine-Fehler: %@",
            es: "Error del Motor: %@",
            fr: "Erreur Moteur : %@",
            it: "Errore Motore: %@"
        ),
        "studio.tab.video": (
            tr: "🎬 Video Modu",
            en: "🎬 Video Mode",
            de: "🎬 Video",
            es: "🎬 Video",
            fr: "🎬 Vidéo",
            it: "🎬 Video"
        ),
        "studio.tab.photo": (
            tr: "📸 Fotoğraf Modu",
            en: "📸 Photo Mode",
            de: "📸 Foto",
            es: "📸 Foto",
            fr: "📸 Photo",
            it: "📸 Foto"
        ),
        "studio.tab.live": (
            tr: "📷 Canlı Kamera",
            en: "📷 Live Camera",
            de: "📷 Live-Kamera",
            es: "📷 Cámara en Vivo",
            fr: "📷 Caméra Live",
            it: "📷 Camera Live"
        ),
        "studio.btn.preview_video": (
            tr: "Bu Kareyi Önizle",
            en: "Preview Frame",
            de: "Vorschau",
            es: "Previsualizar",
            fr: "Aperçu",
            it: "Anteprima"
        ),
        "studio.btn.preview_photo": (
            tr: "Fotoğrafı Önizle",
            en: "Preview Photo",
            de: "Foto-Vorschau",
            es: "Previsualizar Foto",
            fr: "Aperçu Photo",
            it: "Anteprima Foto"
        ),
        "studio.btn.render_video": (
            tr: "Videoyu Dışa Aktar",
            en: "Export Video",
            de: "Video exportieren",
            es: "Exportar Video",
            fr: "Exporter Vidéo",
            it: "Esporta Video"
        ),
        "studio.btn.render_photo": (
            tr: "Fotoğrafı Kaydet (.png / .jpg)",
            en: "Save Photo (.png / .jpg)",
            de: "Foto speichern (.png / .jpg)",
            es: "Guardar Foto (.png / .jpg)",
            fr: "Enregistrer Photo (.png / .jpg)",
            it: "Salva Foto (.png / .jpg)"
        ),
        "studio.btn.analyze_video": (
            tr: "Videodaki Kişileri Tara",
            en: "Scan People in Video",
            de: "Personen im Video scannen",
            es: "Escanear Personas en Video",
            fr: "Scanner Visages Vidéo",
            it: "Scansiona Persone Video"
        ),
        "studio.btn.analyze_photo": (
            tr: "Fotoğraftaki Kişileri Tara",
            en: "Scan People in Photo",
            de: "Personen im Foto scannen",
            es: "Escanear Personas en Foto",
            fr: "Scanner Visages Photo",
            it: "Scansiona Persone Foto"
        ),
        "studio.sec.media": (
            tr: "1. Medya ve Kimlikler",
            en: "1. Media & Identities",
            de: "1. Medien & Identitäten",
            es: "1. Medios e Identidades",
            fr: "1. Médias & Identités",
            it: "1. Media & Identità"
        ),
        "studio.btn.pick_video": (
            tr: "Hedef Video Seç (.mp4 / .mov)",
            en: "Select Target Video (.mp4 / .mov)",
            de: "Zielvideo wählen (.mp4 / .mov)",
            es: "Elegir Video (.mp4 / .mov)",
            fr: "Choisir Vidéo (.mp4 / .mov)",
            it: "Seleziona Video (.mp4 / .mov)"
        ),
        "studio.btn.pick_photo": (
            tr: "Hedef Fotoğraf Seç (.png / .jpg / .heic)",
            en: "Select Target Photo (.png / .jpg / .heic)",
            de: "Zielfoto wählen (.png / .jpg / .heic)",
            es: "Elegir Foto (.png / .jpg / .heic)",
            fr: "Choisir Photo (.png / .jpg / .heic)",
            it: "Seleziona Foto (.png / .jpg / .heic)"
        ),
        "studio.btn.pick_sources": (
            tr: "Kaynak Yüz Ekle (Çoklu Açı)",
            en: "Add Source Face (Multi-Angle)",
            de: "Quellgesicht hinzufügen",
            es: "Añadir Rostro (Multiángulo)",
            fr: "Ajouter Visage Source",
            it: "Aggiungi Volto Sorgente"
        ),
        "studio.lbl.source_count_zero": (
            tr: "0 referans yüz seçili",
            en: "0 reference faces selected",
            de: "0 Referenzgesichter gewählt",
            es: "0 rostros seleccionados",
            fr: "0 visage sélectionné",
            it: "0 volti selezionati"
        ),
        "studio.lbl.source_count_n": (
            tr: "%d referans fotoğraf birleştirilecek",
            en: "%d reference photos will be merged",
            de: "%d Referenzfotos werden kombiniert",
            es: "Se combinarán %d fotos",
            fr: "%d photos seront fusionnées",
            it: "%d foto saranno unite"
        ),
        "studio.lbl.thumbs_empty": (
            tr: "Seçilen kaynak yüz küçük resimleri burada görünür",
            en: "Selected source face thumbnails appear here",
            de: "Vorschaubilder der Quellgesichter erscheinen hier",
            es: "Las miniaturas de rostros aparecerán aquí",
            fr: "Les vignettes de visages apparaissent ici",
            it: "Le miniature dei volti appariranno qui"
        ),
        "studio.lbl.media_empty": (
            tr: "Video veya fotoğraf seçilmedi",
            en: "No video or photo selected",
            de: "Kein Video oder Foto gewählt",
            es: "Ningún video o foto seleccionado",
            fr: "Aucune vidéo ou photo choisie",
            it: "Nessun video o foto selezionati"
        ),
        "studio.lbl.video_empty": (
            tr: "Video seçilmedi (.mp4 / .mov)",
            en: "No video selected (.mp4 / .mov)",
            de: "Kein Video gewählt (.mp4 / .mov)",
            es: "Sin video (.mp4 / .mov)",
            fr: "Aucune vidéo (.mp4 / .mov)",
            it: "Nessun video (.mp4 / .mov)"
        ),
        "studio.lbl.photo_empty": (
            tr: "Hedef fotoğraf seçilmedi (.png / .jpg / .heic)",
            en: "No target photo selected (.png / .jpg / .heic)",
            de: "Kein Zielfoto gewählt (.png / .jpg / .heic)",
            es: "Sin foto (.png / .jpg / .heic)",
            fr: "Aucune photo (.png / .jpg / .heic)",
            it: "Nessuna foto (.png / .jpg / .heic)"
        ),
        "studio.sec.persons": (
            tr: "Tespit Edilen Kişiler (A→X, B→Y)",
            en: "Detected People (A→X, B→Y)",
            de: "Erkannte Personen (A→X, B→Y)",
            es: "Personas Detectadas (A→X, B→Y)",
            fr: "Personnes Détectées (A→X, B→Y)",
            it: "Persone Rilevate (A→X, B→Y)"
        ),
        "studio.clusters.empty_default": (
            tr: "Video veya fotoğraf tarandığında sahnedeki benzersiz kişiler burada listelenir.",
            en: "Unique people in the scene appear here after scanning.",
            de: "Erkannte Personen erscheinen hier nach dem Scan.",
            es: "Las personas detectadas aparecerán aquí tras escanear.",
            fr: "Les personnes détectées s'affichent ici après l'analyse.",
            it: "Le persone rilevate appariranno qui dopo la scansione."
        ),
        "studio.clusters.empty_photo_hint": (
            tr: "Fotoğraftaki yüzleri görmek için 'Fotoğraftaki Kişileri Tara'ya tıklayın.",
            en: "Click 'Scan People in Photo' to detect faces.",
            de: "Klicken Sie auf 'Personen im Foto scannen'.",
            es: "Pulse 'Escanear Personas en Foto' para detectar rostros.",
            fr: "Cliquez sur 'Scanner Visages Photo' pour détecter.",
            it: "Premi 'Scansiona Persone Foto' per rilevare i volti."
        ),
        "studio.clusters.empty_photo_wait": (
            tr: "Fotoğraf tarandığında içindeki kişiler burada listelenir.",
            en: "Detected people in the photo will appear here.",
            de: "Personen im Foto werden nach dem Scan hier gelistet.",
            es: "Las personas en la foto aparecerán aquí.",
            fr: "Les personnes de la photo s'afficheront ici.",
            it: "Le persone nella foto appariranno qui."
        ),
        "studio.clusters.scanning_video": (
            tr: "Videodaki kişiler taranıyor...",
            en: "Scanning people in video...",
            de: "Personen im Video werden gescannt...",
            es: "Escaneando personas en el video...",
            fr: "Analyse des visages dans la vidéo...",
            it: "Scansione persone nel video..."
        ),
        "studio.clusters.scanning_photo": (
            tr: "Fotoğraftaki yüzler taranıyor...",
            en: "Scanning faces in photo...",
            de: "Gesichter im Foto werden gescannt...",
            es: "Escaneando rostros en la foto...",
            fr: "Analyse des visages dans la photo...",
            it: "Scansione volti nella foto..."
        ),
        "studio.clusters.empty_video_wait": (
            tr: "Video tarandığında sahnedeki benzersiz kişiler burada listelenir.",
            en: "Unique people in the video will appear here after scanning.",
            de: "Personen im Video werden nach dem Scan hier gelistet.",
            es: "Las personas del video aparecerán aquí tras escanear.",
            fr: "Les personnes de la vidéo s'afficheront ici.",
            it: "Le persone del video appariranno qui dopo la scansione."
        ),
        "studio.clusters.none_photo": (
            tr: "Bu fotoğrafta yüz tespit edilemedi.",
            en: "No faces detected in this photo.",
            de: "Keine Gesichter in diesem Foto erkannt.",
            es: "No se detectaron rostros en esta foto.",
            fr: "Aucun visage détecté dans cette photo.",
            it: "Nessun volto rilevato in questa foto."
        ),
        "studio.clusters.none_video": (
            tr: "Bu videoda yüz tespit edilemedi.",
            en: "No faces detected in this video.",
            de: "Keine Gesichter in diesem Video erkannt.",
            es: "No se detectaron rostros en este video.",
            fr: "Aucun visage détecté dans cette vidéo.",
            it: "Nessun volto rilevato in questo video."
        ),
        "studio.clusters.samples": (
            tr: "%@ (%d örnek)",
            en: "%@ (%d samples)",
            de: "%@ (%d Treffer)",
            es: "%@ (%d muestras)",
            fr: "%@ (%d apparitions)",
            it: "%@ (%d campioni)"
        ),
        "studio.clusters.assigned": (
            tr: "%d Yüz Atandı ✓",
            en: "%d Face(s) ✓",
            de: "%d Gesicht(er) ✓",
            es: "%d Rostro(s) ✓",
            fr: "%d Visage(s) ✓",
            it: "%d Volto/i ✓"
        ),
        "studio.clusters.assign_btn": (
            tr: "Yüz Ata...",
            en: "Assign Face...",
            de: "Zuweisen...",
            es: "Asignar...",
            fr: "Assigner...",
            it: "Assegna..."
        ),
        "studio.clusters.swap_tooltip": (
            tr: "Bu kişinin yüzünü değiştir",
            en: "Swap this person's face",
            de: "Gesicht dieser Person tauschen",
            es: "Cambiar el rostro de esta persona",
            fr: "Échanger le visage de cette personne",
            it: "Sostituisci il volto di questa persona"
        ),
        "studio.frame.empty": (
            tr: "Kare: 0 / 0 • Süre: —",
            en: "Frame: 0 / 0 • Dur: —",
            de: "Bild: 0 / 0 • Dauer: —",
            es: "Fot.: 0 / 0 • Dur: —",
            fr: "Img : 0 / 0 • Durée : —",
            it: "Fot.: 0 / 0 • Durata: —"
        ),
        "studio.frame.photo_mode": (
            tr: "Fotoğraf Modu",
            en: "Photo Mode",
            de: "Fotomodus",
            es: "Modo Foto",
            fr: "Mode Photo",
            it: "Modalità Foto"
        ),
        "studio.frame.photo_before_after": (
            tr: "Fotoğraf Modu — Önce / Sonra",
            en: "Photo Mode — Before / After",
            de: "Fotomodus — Vorher / Nachher",
            es: "Modo Foto — Antes / Después",
            fr: "Mode Photo — Avant / Après",
            it: "Modalità Foto — Prima / Dopo"
        ),
        "studio.frame.photo_dims": (
            tr: "Fotoğraf: %d×%d px",
            en: "Photo: %d×%d px",
            de: "Foto: %d×%d px",
            es: "Foto: %d×%d px",
            fr: "Photo : %d×%d px",
            it: "Foto: %d×%d px"
        ),
        "studio.frame.photo_ms": (
            tr: "Fotoğraf • %d ms",
            en: "Photo • %d ms",
            de: "Foto • %d ms",
            es: "Foto • %d ms",
            fr: "Photo • %d ms",
            it: "Foto • %d ms"
        ),
        "studio.frame.video_dur": (
            tr: "Kare: %d / %d • %.1f sn",
            en: "Frame: %d / %d • %.1f s",
            de: "Bild: %d / %d • %.1f s",
            es: "Fot.: %d / %d • %.1f s",
            fr: "Img : %d / %d • %.1f s",
            it: "Fot.: %d / %d • %.1f s"
        ),
        "studio.frame.video_pos": (
            tr: "Kare: %d / %d • %.2f sn",
            en: "Frame: %d / %d • %.2f s",
            de: "Bild: %d / %d • %.2f s",
            es: "Fot.: %d / %d • %.2f s",
            fr: "Img : %d / %d • %.2f s",
            it: "Fot.: %d / %d • %.2f s"
        ),
        "studio.frame.video_simple": (
            tr: "Kare: %d / %d",
            en: "Frame: %d / %d",
            de: "Bild: %d / %d",
            es: "Fot.: %d / %d",
            fr: "Img : %d / %d",
            it: "Fot.: %d / %d"
        ),
        "studio.frame.video_ms": (
            tr: "Kare: %d • %d ms",
            en: "Frame: %d • %d ms",
            de: "Bild: %d • %d ms",
            es: "Fot.: %d • %d ms",
            fr: "Img : %d • %d ms",
            it: "Fot.: %d • %d ms"
        ),
        "studio.job.ready_default": (
            tr: "Hazır — Apple M5 Max (CoreML + MPS + VideoToolbox)",
            en: "Ready — Apple M5 Max (CoreML + MPS + VideoToolbox)",
            de: "Bereit — Apple M5 Max (CoreML + MPS + VideoToolbox)",
            es: "Listo — Apple M5 Max (CoreML + MPS + VideoToolbox)",
            fr: "Prêt — Apple M5 Max (CoreML + MPS + VideoToolbox)",
            it: "Pronto — Apple M5 Max (CoreML + MPS + VideoToolbox)"
        ),
        "studio.job.decode_fallback": (
            tr: "Video karesi çözülemedi; AI arka uç ile önizleme yapabilirsiniz.",
            en: "Could not decode frame locally; use AI backend preview.",
            de: "Bild konnte nicht lokal dekodiert werden; KI-Vorschau nutzen.",
            es: "No se pudo decodificar el fotograma; use la vista previa IA.",
            fr: "Décodage local impossible ; utilisez l'aperçu IA.",
            it: "Impossibile decodificare il fotogramma; usa l'anteprima IA."
        ),
        "studio.job.analyzing_photo": (
            tr: "Fotoğraftaki yüzler tespit ediliyor...",
            en: "Detecting faces in photo...",
            de: "Gesichter im Foto werden erkannt...",
            es: "Detectando rostros en la foto...",
            fr: "Détection des visages dans la photo...",
            it: "Rilevamento volti nella foto..."
        ),
        "studio.job.analyzed_photo": (
            tr: "Fotoğrafta %d kişi yüzü tespit edildi.",
            en: "Detected %d face(s) in photo.",
            de: "%d Gesicht(er) im Foto erkannt.",
            es: "%d rostro(s) detectado(s) en la foto.",
            fr: "%d visage(s) détecté(s) dans la photo.",
            it: "%d volto/i rilevato/i nella foto."
        ),
        "studio.job.analyze_photo_err": (
            tr: "Fotoğraf analiz hatası: %@",
            en: "Photo analysis error: %@",
            de: "Foto-Analysefehler: %@",
            es: "Error de análisis de foto: %@",
            fr: "Erreur d'analyse photo : %@",
            it: "Errore analisi foto: %@"
        ),
        "studio.job.analyzing_video": (
            tr: "Video analiz ediliyor ve yüzler kümeleniyor...",
            en: "Analyzing video and clustering faces...",
            de: "Video wird analysiert und Gesichter gruppiert...",
            es: "Analizando video y agrupando rostros...",
            fr: "Analyse vidéo et regroupement des visages...",
            it: "Analisi video e raggruppamento volti..."
        ),
        "studio.job.analyzed_video": (
            tr: "%d benzersiz kişi profili tespit edildi.",
            en: "Detected %d unique person profile(s).",
            de: "%d eindeutige Personenprofil(e) erkannt.",
            es: "Se detectaron %d perfiles únicos.",
            fr: "%d profil(s) unique(s) détecté(s).",
            it: "%d profilo/i unico/i rilevato/i."
        ),
        "studio.job.analyze_video_err": (
            tr: "Analiz hatası: %@",
            en: "Analysis error: %@",
            de: "Analysefehler: %@",
            es: "Error de análisis: %@",
            fr: "Erreur d'analyse : %@",
            it: "Errore di analisi: %@"
        ),
        "studio.job.preview_photo_busy": (
            tr: "Fotoğraf yüz değiştirme önizlemesi hazırlanıyor...",
            en: "Generating photo face-swap preview...",
            de: "Foto-Vorschau wird erstellt...",
            es: "Generando vista previa de foto...",
            fr: "Génération de l'aperçu photo...",
            it: "Generazione anteprima foto..."
        ),
        "studio.job.preview_photo_done": (
            tr: "Fotoğraf önizlemesi tamamlandı: %d yüz değiştirildi (%.0f ms).",
            en: "Photo preview done: %d face(s) swapped (%.0f ms).",
            de: "Foto-Vorschau fertig: %d Gesicht(er) getauscht (%.0f ms).",
            es: "Vista previa lista: %d rostro(s) cambiado(s) (%.0f ms).",
            fr: "Aperçu photo terminé : %d visage(s) échangé(s) (%.0f ms).",
            it: "Anteprima foto completata: %d volto/i sostituito/i (%.0f ms)."
        ),
        "studio.job.preview_photo_err": (
            tr: "Fotoğraf önizleme hatası: %@",
            en: "Photo preview error: %@",
            de: "Foto-Vorschaufehler: %@",
            es: "Error en vista previa de foto: %@",
            fr: "Erreur d'aperçu photo : %@",
            it: "Errore anteprima foto: %@"
        ),
        "studio.job.preview_frame_busy": (
            tr: "Kare %d işleniyor...",
            en: "Processing frame %d...",
            de: "Bild %d wird verarbeitet...",
            es: "Procesando fotograma %d...",
            fr: "Traitement de l'image %d...",
            it: "Elaborazione fotogramma %d..."
        ),
        "studio.job.preview_frame_done": (
            tr: "Önizleme tamamlandı: %d yüz değiştirildi (%.0f ms).",
            en: "Preview ready: %d face(s) swapped (%.0f ms).",
            de: "Vorschau fertig: %d Gesicht(er) getauscht (%.0f ms).",
            es: "Vista previa lista: %d rostro(s) cambiado(s) (%.0f ms).",
            fr: "Aperçu prêt : %d visage(s) échangé(s) (%.0f ms).",
            it: "Anteprima pronta: %d volto/i sostituito/i (%.0f ms)."
        ),
        "studio.job.preview_frame_err": (
            tr: "Önizleme hatası: %@",
            en: "Preview error: %@",
            de: "Vorschaufehler: %@",
            es: "Error de vista previa: %@",
            fr: "Erreur d'aperçu : %@",
            it: "Errore anteprima: %@"
        ),
        "studio.job.render_starting": (
            tr: "Sıfır-disk akış işleme başlatılıyor...",
            en: "Starting zero-disk stream render...",
            de: "Zero-Disk-Stream-Export wird gestartet...",
            es: "Iniciando renderizado sin disco...",
            fr: "Démarrage du rendu flux sans disque...",
            it: "Avvio rendering stream zero-disk..."
        ),
        "studio.job.render_start_err": (
            tr: "Başlatma hatası: %@",
            en: "Launch error: %@",
            de: "Startfehler: %@",
            es: "Error de inicio: %@",
            fr: "Erreur de démarrage : %@",
            it: "Errore di avvio: %@"
        ),
        "studio.job.photo_export_busy": (
            tr: "Tam çözünürlüklü fotoğraf işleniyor ve kaydediliyor...",
            en: "Processing and saving full-resolution photo...",
            de: "Foto wird in voller Auflösung verarbeitet und gespeichert...",
            es: "Procesando y guardando foto en resolución completa...",
            fr: "Traitement et enregistrement en pleine résolution...",
            it: "Elaborazione e salvataggio foto a piena risoluzione..."
        ),
        "studio.job.photo_export_done": (
            tr: "Fotoğraf kaydedildi: %d yüz (%.0f ms) → %@",
            en: "Photo saved: %d face(s) (%.0f ms) → %@",
            de: "Foto gespeichert: %d Gesicht(er) (%.0f ms) → %@",
            es: "Foto guardada: %d rostro(s) (%.0f ms) → %@",
            fr: "Photo enregistrée : %d visage(s) (%.0f ms) → %@",
            it: "Foto salvata: %d volto/i (%.0f ms) → %@"
        ),
        "studio.job.photo_export_err": (
            tr: "Fotoğraf kaydetme hatası: %@",
            en: "Photo save error: %@",
            de: "Fehler beim Speichern des Fotos: %@",
            es: "Error al guardar la foto: %@",
            fr: "Erreur d'enregistrement photo : %@",
            it: "Errore salvataggio foto: %@"
        ),
        "studio.job.progress": (
            tr: "İşleniyor: %d/%d kare (%%%d) • Hız: %.1f FPS",
            en: "Processing: %d/%d frames (%d%%) • Speed: %.1f FPS",
            de: "Verarbeitung: %d/%d Bilder (%d%%) • Tempo: %.1f FPS",
            es: "Procesando: %d/%d fot. (%d%%) • Vel.: %.1f FPS",
            fr: "Traitement : %d/%d img (%d%%) • Vitesse : %.1f FPS",
            it: "Elaborazione: %d/%d fot. (%d%%) • Vel.: %.1f FPS"
        ),
        "studio.job.completed": (
            tr: "Tamamlandı: %d kare, %.1f sn (Ortalama %.1f FPS) → %@",
            en: "Completed: %d frames, %.1f s (Avg %.1f FPS) → %@",
            de: "Fertig: %d Bilder, %.1f s (Ø %.1f FPS) → %@",
            es: "Completado: %d fot., %.1f s (Prom. %.1f FPS) → %@",
            fr: "Terminé : %d img, %.1f s (Moy. %.1f FPS) → %@",
            it: "Completato: %d fot., %.1f s (Media %.1f FPS) → %@"
        ),
        "studio.job.cancelled": (
            tr: "Kullanıcı tarafından iptal edildi.",
            en: "Cancelled by user.",
            de: "Vom Benutzer abgebrochen.",
            es: "Cancelado por el usuario.",
            fr: "Annulé par l'utilisateur.",
            it: "Annullato dall'utente."
        ),
        "studio.job.failed": (
            tr: "Hata: %@",
            en: "Error: %@",
            de: "Fehler: %@",
            es: "Error: %@",
            fr: "Erreur : %@",
            it: "Errore: %@"
        ),
        "studio.job.downloading": (
            tr: "%@ ağırlıkları indiriliyor (büyük dosya, arka planda devam eder)...",
            en: "Downloading %@ weights (large file, continues in background)...",
            de: "%@-Gewichte werden geladen (große Datei, läuft im Hintergrund)...",
            es: "Descargando pesos de %@ (archivo grande, en segundo plano)...",
            fr: "Téléchargement des poids %@ (fichier volumineux en arrière-plan)...",
            it: "Download dei pesi %@ (file grande, continua in background)..."
        ),
        "studio.job.downloaded": (
            tr: "%@ indirildi ve kullanıma hazır.",
            en: "%@ downloaded and ready to use.",
            de: "%@ heruntergeladen und einsatzbereit.",
            es: "%@ descargado y listo para usar.",
            fr: "%@ téléchargé et prêt à l'emploi.",
            it: "%@ scaricato e pronto all'uso."
        ),
        "studio.job.download_err": (
            tr: "İndirme hatası (%@): %@",
            en: "Download error (%@): %@",
            de: "Downloadfehler (%@): %@",
            es: "Error de descarga (%@): %@",
            fr: "Erreur de téléchargement (%@) : %@",
            it: "Errore di download (%@): %@"
        ),
        "studio.age.years": (
            tr: "%d yıl",
            en: "%d yr",
            de: "%d J.",
            es: "%d a.",
            fr: "%d ans",
            it: "%d a."
        ),
        "studio.age.plus_years": (
            tr: "+%d yıl",
            en: "+%d yr",
            de: "+%d J.",
            es: "+%d a.",
            fr: "+%d ans",
            it: "+%d a."
        ),
        "studio.lipsync.checking": (
            tr: "MuseTalk / LatentSync durumu kontrol ediliyor...",
            en: "Checking MuseTalk / LatentSync status...",
            de: "MuseTalk / LatentSync wird geprüft...",
            es: "Comprobando estado MuseTalk / LatentSync...",
            fr: "Vérification MuseTalk / LatentSync...",
            it: "Controllo stato MuseTalk / LatentSync..."
        ),
        "studio.lipsync.status": (
            tr: "MuseTalk: %@ • LatentSync: %@",
            en: "MuseTalk: %@ • LatentSync: %@",
            de: "MuseTalk: %@ • LatentSync: %@",
            es: "MuseTalk: %@ • LatentSync: %@",
            fr: "MuseTalk : %@ • LatentSync : %@",
            it: "MuseTalk: %@ • LatentSync: %@"
        ),
        "studio.lipsync.ready": (
            tr: "Hazır",
            en: "Ready",
            de: "Bereit",
            es: "Listo",
            fr: "Prêt",
            it: "Pronto"
        ),
        "studio.lipsync.downloadable": (
            tr: "İndirilebilir",
            en: "Available",
            de: "Verfügbar",
            es: "Descargable",
            fr: "Téléchargeable",
            it: "Scaricabile"
        ),
        "studio.btn.dl_musetalk": (
            tr: "MuseTalk v1.5 İndir (3.2 GB)",
            en: "Download MuseTalk v1.5 (3.2 GB)",
            de: "MuseTalk v1.5 laden (3.2 GB)",
            es: "Descargar MuseTalk v1.5 (3.2 GB)",
            fr: "Télécharger MuseTalk v1.5 (3.2 Go)",
            it: "Scarica MuseTalk v1.5 (3.2 GB)"
        ),
        "studio.btn.dl_latentsync": (
            tr: "LatentSync 1.5 İndir (4.8 GB)",
            en: "Download LatentSync 1.5 (4.8 GB)",
            de: "LatentSync 1.5 laden (4.8 GB)",
            es: "Descargar LatentSync 1.5 (4.8 GB)",
            fr: "Télécharger LatentSync 1.5 (4.8 Go)",
            it: "Scarica LatentSync 1.5 (4.8 GB)"
        ),

        // MARK: - Studio Right Inspector Sections & Controls
        "studio.sec.swap": (
            tr: "2. Yüz Değiştirme & Çözünürlük",
            en: "2. Face-Swap & Resolution",
            de: "2. Face-Swap & Auflösung",
            es: "2. Face-Swap y Resolución",
            fr: "2. Face-Swap & Résolution",
            it: "2. Face-Swap & Risoluzione"
        ),
        "studio.lbl.swapper": (
            tr: "Swap Motoru",
            en: "Swap Engine",
            de: "Swap-Engine",
            es: "Motor Swap",
            fr: "Moteur Swap",
            it: "Motore Swap"
        ),
        "studio.lbl.pixel_boost": (
            tr: "Pixel Boost",
            en: "Pixel Boost",
            de: "Pixel Boost",
            es: "Pixel Boost",
            fr: "Pixel Boost",
            it: "Pixel Boost"
        ),
        "studio.lbl.identity": (
            tr: "Kimlik Dengesi",
            en: "Identity Balance",
            de: "Identitätsbalance",
            es: "Balance Identidad",
            fr: "Équilibre Identité",
            it: "Bilancio Identità"
        ),
        "studio.lbl.detector": (
            tr: "Yüz Dedektörü",
            en: "Face Detector",
            de: "Gesichtsdetektor",
            es: "Detector Facial",
            fr: "Détecteur Facial",
            it: "Rilevatore Volti"
        ),
        "studio.sw.landmarker68": (
            tr: "68→5 Hassas Landmark",
            en: "68→5 Precise Landmarks",
            de: "68→5 Präzise Landmarks",
            es: "Puntos 68→5 Precisos",
            fr: "Repères 68→5 Précis",
            it: "Landmark Precisi 68→5"
        ),
        "studio.sec.mask": (
            tr: "3. Maske, Renk & Stabilizasyon",
            en: "3. Mask, Color & Stabilization",
            de: "3. Maske, Farbe & Stabilisierung",
            es: "3. Máscara, Color y Estabilización",
            fr: "3. Masque, Couleur & Stabilisation",
            it: "3. Maschera, Colore & Stabilizz."
        ),
        "studio.lbl.xseg": (
            tr: "Oklüzyon (XSeg)",
            en: "Occlusion (XSeg)",
            de: "Verdeckung (XSeg)",
            es: "Oclusión (XSeg)",
            fr: "Occlusion (XSeg)",
            it: "Occlusione (XSeg)"
        ),
        "studio.lbl.bisenet_parser": (
            tr: "BiSeNet Parser",
            en: "BiSeNet Parser",
            de: "BiSeNet-Parser",
            es: "Parser BiSeNet",
            fr: "Analyseur BiSeNet",
            it: "Parser BiSeNet"
        ),
        "studio.sw.bisenet": (
            tr: "BiSeNet Yüz Maskesi",
            en: "BiSeNet Face Mask",
            de: "BiSeNet Gesichtsmaske",
            es: "Máscara Facial BiSeNet",
            fr: "Masque Facial BiSeNet",
            it: "Maschera Facciale BiSeNet"
        ),
        "studio.sw.glasses": (
            tr: "Gözlük Çerçevesini Koru",
            en: "Preserve Eyeglass Frame",
            de: "Brillenrahmen erhalten",
            es: "Preservar Montura Gafas",
            fr: "Préserver Monture Lunettes",
            it: "Preserva Montatura Occhiali"
        ),
        "studio.sw.eyes": (
            tr: "Hedef Gözlerini Koru",
            en: "Preserve Target Eyes",
            de: "Zielaugen erhalten",
            es: "Preservar Ojos Destino",
            fr: "Préserver Yeux Cible",
            it: "Preserva Occhi Destinazione"
        ),
        "studio.sw.mouth": (
            tr: "Hedef Ağzını Koru",
            en: "Preserve Target Mouth",
            de: "Zielmund erhalten",
            es: "Preservar Boca Destino",
            fr: "Préserver Bouche Cible",
            it: "Preserva Bocca Destinazione"
        ),
        "studio.lbl.area_mask": (
            tr: "Alan Maskesi",
            en: "Region Mask",
            de: "Bereichsmaske",
            es: "Máscara de Área",
            fr: "Masque de Zone",
            it: "Maschera Area"
        ),
        "studio.sw.sam2": (
            tr: "SAM 2.1 Zor Sahne",
            en: "SAM 2.1 Complex Scene",
            de: "SAM 2.1 Schwere Szene",
            es: "SAM 2.1 Escena Difícil",
            fr: "SAM 2.1 Scène Difficile",
            it: "SAM 2.1 Scena Complessa"
        ),
        "studio.lbl.padding": (
            tr: "Kenar Boşluğu (%)",
            en: "Edge Padding (%)",
            de: "Randabstand (%)",
            es: "Margen Borde (%)",
            fr: "Marge Bord (%)",
            it: "Margine Bordo (%)"
        ),
        "studio.lbl.feather": (
            tr: "Kenar Yumuşatma",
            en: "Edge Feather",
            de: "Kantenglättung",
            es: "Suavizado Borde",
            fr: "Adoucissement Bord",
            it: "Sfumatura Bordo"
        ),
        "studio.sw.lab": (
            tr: "Cilt LAB Renk Uyumu",
            en: "Skin LAB Color Match",
            de: "Haut-LAB-Farbabgleich",
            es: "Ajuste Color LAB Piel",
            fr: "Accord Couleur LAB Peau",
            it: "Adattamento Colore LAB"
        ),
        "studio.lbl.lab_strength": (
            tr: "Renk Uyumu Gücü",
            en: "Color Match Strength",
            de: "Farbabgleich-Stärke",
            es: "Fuerza Color",
            fr: "Force Couleur",
            it: "Forza Colore"
        ),
        "studio.sw.poisson": (
            tr: "Poisson Harmanlama (Doğal Işık)",
            en: "Poisson Blending (Natural Light)",
            de: "Poisson-Blending (Nat. Licht)",
            es: "Fusión Poisson (Luz Natural)",
            fr: "Fusion Poisson (Lumière Nat.)",
            it: "Fusione Poisson (Luce Nat.)"
        ),
        "studio.lbl.sharpen": (
            tr: "Keskinleştirme",
            en: "Sharpening",
            de: "Schärfen",
            es: "Nitidez",
            fr: "Netteté",
            it: "Nitidezza"
        ),
        "studio.sw.temporal": (
            tr: "One-Euro Stabilizasyon",
            en: "One-Euro Stabilization",
            de: "One-Euro-Stabilisierung",
            es: "Estabilización One-Euro",
            fr: "Stabilisation One-Euro",
            it: "Stabilizzazione One-Euro"
        ),
        "studio.sec.restorer": (
            tr: "4. FFHQ 512/1024 Restorasyon",
            en: "4. FFHQ 512/1024 Restoration",
            de: "4. FFHQ 512/1024 Restaurierung",
            es: "4. Restauración FFHQ 512/1024",
            fr: "4. Restauration FFHQ 512/1024",
            it: "4. Restauro FFHQ 512/1024"
        ),
        "studio.lbl.restorer": (
            tr: "Restorasyon",
            en: "Restoration",
            de: "Restaurierung",
            es: "Restauración",
            fr: "Restauration",
            it: "Restauro"
        ),
        "studio.lbl.cf_weight": (
            tr: "CodeFormer Sadakat",
            en: "CodeFormer Fidelity",
            de: "CodeFormer-Treue",
            es: "Fidelidad CodeFormer",
            fr: "Fidélité CodeFormer",
            it: "Fedeltà CodeFormer"
        ),
        "studio.lbl.restorer_blend": (
            tr: "Karışım Oranı",
            en: "Blend Ratio",
            de: "Mischverhältnis",
            es: "Mezcla",
            fr: "Taux de Mélange",
            it: "Rapporto Fusione"
        ),
        "studio.sec.creative": (
            tr: "5. Yaratıcı Ek Modüller",
            en: "5. Creative Modules",
            de: "5. Kreative Module",
            es: "5. Módulos Creativos",
            fr: "5. Modules Créatifs",
            it: "5. Moduli Creativi"
        ),
        "studio.lbl.age": (
            tr: "FRAN Yaş",
            en: "FRAN Age",
            de: "FRAN-Alter",
            es: "Edad FRAN",
            fr: "Âge FRAN",
            it: "Età FRAN"
        ),
        "studio.lbl.expression": (
            tr: "LivePortrait İfade",
            en: "LivePortrait Expression",
            de: "LivePortrait-Mimik",
            es: "Expresión LivePortrait",
            fr: "Expression LivePortrait",
            it: "Espressione LivePortrait"
        ),
        "studio.sec.lipsync": (
            tr: "6. Dudak Senkronu & Çıktı",
            en: "6. Lip-Sync & Output",
            de: "6. Lippensynchron. & Ausgabe",
            es: "6. Sincronía Labial y Salida",
            fr: "6. Synchro Labiale & Sortie",
            it: "6. Lip-Sync & Uscita"
        ),
        "studio.lbl.encoder": (
            tr: "Video Kodlayıcı",
            en: "Video Encoder",
            de: "Video-Encoder",
            es: "Codificador",
            fr: "Encodeur Vidéo",
            it: "Codificatore"
        ),

        // MARK: - Studio Panels & Alerts
        "studio.panel.pick_video": (
            tr: "İşlenecek Hedef Videoyu Seçin",
            en: "Select Target Video to Process",
            de: "Zielvideo zur Verarbeitung wählen",
            es: "Seleccione el Video a Procesar",
            fr: "Choisissez la Vidéo à Traiter",
            it: "Seleziona il Video da Elaborare"
        ),
        "studio.panel.pick_photo": (
            tr: "Yüzü Değiştirilecek Hedef Fotoğrafı Seçin",
            en: "Select Target Photo to Swap",
            de: "Zielfoto für Gesichtstausch wählen",
            es: "Seleccione la Foto de Destino",
            fr: "Choisissez la Photo Cible",
            it: "Seleziona la Foto di Destinazione"
        ),
        "studio.panel.pick_sources": (
            tr: "Kaynak Yüz Fotoğraflarını Seçin (Çoklu Açı Önerilir)",
            en: "Select Source Face Photos (Multi-Angle Recommended)",
            de: "Quellgesicht-Fotos wählen (Mehrere Winkel empfohlen)",
            es: "Seleccione Fotos de Origen (Multiángulo Recomendado)",
            fr: "Choisissez les Photos Source (Multi-Angles Recommandés)",
            it: "Seleziona Foto Sorgente (Multi-Angolo Consigliato)"
        ),
        "studio.panel.assign_face": (
            tr: "Bu Kişi İçin Hedef Kaynak Yüz Seçin",
            en: "Select Source Face for This Person",
            de: "Quellgesicht für diese Person wählen",
            es: "Elija Rostro de Origen para Esta Persona",
            fr: "Choisissez un Visage Source pour Cette Personne",
            it: "Seleziona Volto Sorgente per Questa Persona"
        ),
        "studio.panel.save_video": (
            tr: "Çıktı Videosunu Kaydet",
            en: "Save Output Video",
            de: "Ausgabevideo speichern",
            es: "Guardar Video de Salida",
            fr: "Enregistrer la Vidéo",
            it: "Salva Video di Uscita"
        ),
        "studio.panel.save_photo": (
            tr: "Yüzü Değiştirilmiş Fotoğrafı Kaydet",
            en: "Save Swapped Photo",
            de: "Getauschtes Foto speichern",
            es: "Guardar Foto Procesada",
            fr: "Enregistrer la Photo Traitée",
            it: "Salva Foto Elaborata"
        ),
        "studio.alert.no_photo_scan.title": (
            tr: "Önce Fotoğraf Seçin",
            en: "Select a Photo First",
            de: "Zuerst Foto wählen",
            es: "Elija una Foto Primero",
            fr: "Choisissez d'abord une Photo",
            it: "Seleziona prima una Foto"
        ),
        "studio.alert.no_photo_scan.msg": (
            tr: "Kişileri tespit etmek için bir hedef fotoğraf seçmelisiniz.",
            en: "Select a target photo first to detect people.",
            de: "Wählen Sie zuerst ein Zielfoto, um Personen zu erkennen.",
            es: "Debe seleccionar una foto de destino para detectar personas.",
            fr: "Sélectionnez d'abord une photo cible pour détecter les visages.",
            it: "Seleziona prima una foto di destinazione per rilevare le persone."
        ),
        "studio.alert.no_video_scan.title": (
            tr: "Önce Video Seçin",
            en: "Select a Video First",
            de: "Zuerst Video wählen",
            es: "Elija un Video Primero",
            fr: "Choisissez d'abord une Vidéo",
            it: "Seleziona prima un Video"
        ),
        "studio.alert.no_video_scan.msg": (
            tr: "Kişi kümelerini çıkarmak için bir .mp4/.mov dosyası seçmelisiniz.",
            en: "Select an .mp4/.mov file to cluster people.",
            de: "Wählen Sie eine .mp4/.mov-Datei, um Personen zu erkennen.",
            es: "Debe elegir un archivo .mp4/.mov para agrupar personas.",
            fr: "Choisissez un fichier .mp4/.mov pour analyser les visages.",
            it: "Seleziona un file .mp4/.mov per raggruppare i volti."
        ),
        "studio.alert.no_photo.title": (
            tr: "Hedef Fotoğraf Seçilmedi",
            en: "No Target Photo Selected",
            de: "Kein Zielfoto gewählt",
            es: "Sin Foto de Destino",
            fr: "Aucune Photo Cible",
            it: "Nessuna Foto Selezionata"
        ),
        "studio.alert.no_photo.msg": (
            tr: "Lütfen önce yüzü değiştirilecek hedef fotoğrafı seçin.",
            en: "Please select a target photo first.",
            de: "Bitte wählen Sie zuerst ein Zielfoto aus.",
            es: "Por favor seleccione primero una foto de destino.",
            fr: "Veuillez d'abord choisir une photo cible.",
            it: "Seleziona prima una foto di destinazione."
        ),
        "studio.alert.no_video.title": (
            tr: "Video Seçilmedi",
            en: "No Video Selected",
            de: "Kein Video gewählt",
            es: "Sin Video Seleccionado",
            fr: "Aucune Vidéo Sélectionnée",
            it: "Nessun Video Selezionato"
        ),
        "studio.alert.no_video.msg": (
            tr: "Lütfen önce işlenecek videoyu seçin.",
            en: "Please select a video to process first.",
            de: "Bitte wählen Sie zuerst ein Video aus.",
            es: "Por favor seleccione primero un video.",
            fr: "Veuillez d'abord sélectionner une vidéo.",
            it: "Seleziona prima un video da elaborare."
        ),
        "studio.alert.no_source.title": (
            tr: "Kaynak Yüz Eksik",
            en: "Missing Source Face",
            de: "Quellgesicht fehlt",
            es: "Falta Rostro de Origen",
            fr: "Visage Source Manquant",
            it: "Volto Sorgente Mancante"
        ),
        "studio.alert.no_source.msg": (
            tr: "Lütfen en az bir kaynak yüz fotoğrafı seçin.",
            en: "Please select at least one source face photo.",
            de: "Bitte wählen Sie mindestens ein Quellgesicht-Foto aus.",
            es: "Por favor seleccione al menos una foto de rostro.",
            fr: "Veuillez choisir au moins une photo de visage source.",
            it: "Seleziona almeno una foto di volto sorgente."
        ),

        // MARK: - Studio Dropdown Options
        "studio.opt.swapper.hyperswap_1a": (
            tr: "HyperSwap 1A (256px • Doğal)",
            en: "HyperSwap 1A (256px • Natural)",
            de: "HyperSwap 1A (256px • Natürlich)",
            es: "HyperSwap 1A (256px • Natural)",
            fr: "HyperSwap 1A (256px • Naturel)",
            it: "HyperSwap 1A (256px • Naturale)"
        ),
        "studio.opt.swapper.hyperswap_1b": (
            tr: "HyperSwap 1B (256px • Kimlik)",
            en: "HyperSwap 1B (256px • Identity)",
            de: "HyperSwap 1B (256px • Identität)",
            es: "HyperSwap 1B (256px • Identidad)",
            fr: "HyperSwap 1B (256px • Identité)",
            it: "HyperSwap 1B (256px • Identità)"
        ),
        "studio.opt.swapper.hyperswap_1c": (
            tr: "HyperSwap 1C (256px • Dengeli)",
            en: "HyperSwap 1C (256px • Balanced)",
            de: "HyperSwap 1C (256px • Ausgewogen)",
            es: "HyperSwap 1C (256px • Equilibrado)",
            fr: "HyperSwap 1C (256px • Équilibré)",
            it: "HyperSwap 1C (256px • Bilanciato)"
        ),
        "studio.opt.swapper.alphaface": (
            tr: "AlphaFace (256px • Zor Açı/Profil)",
            en: "AlphaFace (256px • Hard Angles)",
            de: "AlphaFace (256px • Profil/Winkel)",
            es: "AlphaFace (256px • Ángulos/Perfil)",
            fr: "AlphaFace (256px • Profil/Angles)",
            it: "AlphaFace (256px • Profilo/Angoli)"
        ),
        "studio.opt.swapper.ghost_1": (
            tr: "Ghost 1 (256px • Doğal Işık)",
            en: "Ghost 1 (256px • Natural Light)",
            de: "Ghost 1 (256px • Natürliches Licht)",
            es: "Ghost 1 (256px • Luz Natural)",
            fr: "Ghost 1 (256px • Lumière Nat.)",
            it: "Ghost 1 (256px • Luce Naturale)"
        ),
        "studio.opt.swapper.simswap_512": (
            tr: "SimSwap (512px • Ultra Net)",
            en: "SimSwap (512px • Ultra Sharp)",
            de: "SimSwap (512px • Ultrascharf)",
            es: "SimSwap (512px • Ultra Nítido)",
            fr: "SimSwap (512px • Ultra Net)",
            it: "SimSwap (512px • Ultra Nitido)"
        ),
        "studio.opt.swapper.uniface": (
            tr: "UniFace (256px • FFHQ)",
            en: "UniFace (256px • FFHQ)",
            de: "UniFace (256px • FFHQ)",
            es: "UniFace (256px • FFHQ)",
            fr: "UniFace (256px • FFHQ)",
            it: "UniFace (256px • FFHQ)"
        ),
        "studio.opt.swapper.inswapper": (
            tr: "InSwapper (128px • Çok Hızlı)",
            en: "InSwapper (128px • Very Fast)",
            de: "InSwapper (128px • Sehr schnell)",
            es: "InSwapper (128px • Muy Rápido)",
            fr: "InSwapper (128px • Très Rapide)",
            it: "InSwapper (128px • Molto Veloce)"
        ),
        "studio.opt.boost.512": (
            tr: "512×512 (Önerilen)",
            en: "512×512 (Recommended)",
            de: "512×512 (Empfohlen)",
            es: "512×512 (Recomendado)",
            fr: "512×512 (Recommandé)",
            it: "512×512 (Consigliato)"
        ),
        "studio.opt.boost.768": (
            tr: "768×768 (Yüksek Detay)",
            en: "768×768 (High Detail)",
            de: "768×768 (Hohe Details)",
            es: "768×768 (Alto Detalle)",
            fr: "768×768 (Haute Détail)",
            it: "768×768 (Alto Dettaglio)"
        ),
        "studio.opt.boost.1024": (
            tr: "1024×1024 (Ultra HD)",
            en: "1024×1024 (Ultra HD)",
            de: "1024×1024 (Ultra HD)",
            es: "1024×1024 (Ultra HD)",
            fr: "1024×1024 (Ultra HD)",
            it: "1024×1024 (Ultra HD)"
        ),
        "studio.opt.boost.1x": (
            tr: "1× Model Boyutu (Hızlı)",
            en: "1× Model Size (Fast)",
            de: "1× Modellgröße (Schnell)",
            es: "1× Tamaño Modelo (Rápido)",
            fr: "1× Taille Modèle (Rapide)",
            it: "1× Dim. Modello (Veloce)"
        ),
        "studio.opt.detector.buffalo_l": (
            tr: "Buffalo-L / SCRFD (En İyi Doğruluk)",
            en: "Buffalo-L / SCRFD (Best Accuracy)",
            de: "Buffalo-L / SCRFD (Beste Präzision)",
            es: "Buffalo-L / SCRFD (Mayor Precisión)",
            fr: "Buffalo-L / SCRFD (Précision Max.)",
            it: "Buffalo-L / SCRFD (Massima Precisione)"
        ),
        "studio.opt.detector.yunet": (
            tr: "YuNet (Hafif / Hızlı)",
            en: "YuNet (Light / Fast)",
            de: "YuNet (Leicht / Schnell)",
            es: "YuNet (Ligero / Rápido)",
            fr: "YuNet (Léger / Rapide)",
            it: "YuNet (Leggero / Veloce)"
        ),
        "studio.opt.xseg.ensemble": (
            tr: "XSeg Ensemble (1+2+3 Birleşik)",
            en: "XSeg Ensemble (1+2+3 Combined)",
            de: "XSeg Ensemble (1+2+3 Kombiniert)",
            es: "XSeg Ensemble (1+2+3 Combinado)",
            fr: "XSeg Ensemble (1+2+3 Combiné)",
            it: "XSeg Ensemble (1+2+3 Combinato)"
        ),
        "studio.opt.xseg.1": (
            tr: "XSeg v1 (Hızlı)",
            en: "XSeg v1 (Fast)",
            de: "XSeg v1 (Schnell)",
            es: "XSeg v1 (Rápido)",
            fr: "XSeg v1 (Rapide)",
            it: "XSeg v1 (Veloce)"
        ),
        "studio.opt.xseg.2": (
            tr: "XSeg v2 (Detaylı)",
            en: "XSeg v2 (Detailed)",
            de: "XSeg v2 (Detailliert)",
            es: "XSeg v2 (Detallado)",
            fr: "XSeg v2 (Détaillé)",
            it: "XSeg v2 (Dettagliato)"
        ),
        "studio.opt.xseg.3": (
            tr: "XSeg v3 (İnce Ayrıntı)",
            en: "XSeg v3 (Fine Detail)",
            de: "XSeg v3 (Feine Details)",
            es: "XSeg v3 (Detalle Fino)",
            fr: "XSeg v3 (Détail Fin)",
            it: "XSeg v3 (Dettaglio Fino)"
        ),
        "studio.opt.xseg.none": (
            tr: "Kapalı",
            en: "Off",
            de: "Aus",
            es: "Desactivado",
            fr: "Désactivé",
            it: "Disattivo"
        ),
        "studio.opt.bisenet.34": (
            tr: "BiSeNet ResNet-34 (Hassas)",
            en: "BiSeNet ResNet-34 (Precise)",
            de: "BiSeNet ResNet-34 (Präzise)",
            es: "BiSeNet ResNet-34 (Preciso)",
            fr: "BiSeNet ResNet-34 (Précis)",
            it: "BiSeNet ResNet-34 (Preciso)"
        ),
        "studio.opt.bisenet.18": (
            tr: "BiSeNet ResNet-18 (Hızlı)",
            en: "BiSeNet ResNet-18 (Fast)",
            de: "BiSeNet ResNet-18 (Schnell)",
            es: "BiSeNet ResNet-18 (Rápido)",
            fr: "BiSeNet ResNet-18 (Rapide)",
            it: "BiSeNet ResNet-18 (Veloce)"
        ),
        "studio.opt.area.full": (
            tr: "Tam Yüz",
            en: "Full Face",
            de: "Ganzes Gesicht",
            es: "Rostro Completo",
            fr: "Visage Complet",
            it: "Volto Intero"
        ),
        "studio.opt.area.upper": (
            tr: "Üst Yüz (Göz & Alın)",
            en: "Upper Face (Eyes & Brow)",
            de: "Obergesicht (Augen & Stirn)",
            es: "Parte Superior (Ojos y Frente)",
            fr: "Haut du Visage (Yeux & Front)",
            it: "Parte Superiore (Occhi e Fronte)"
        ),
        "studio.opt.area.lower": (
            tr: "Alt Yüz (Yanak & Çene)",
            en: "Lower Face (Cheek & Chin)",
            de: "Untergesicht (Wange & Kinn)",
            es: "Parte Inferior (Mejilla y Mentón)",
            fr: "Bas du Visage (Joues & Menton)",
            it: "Parte Inferiore (Guance e Mento)"
        ),
        "studio.opt.area.mouth": (
            tr: "Yalnız Ağız",
            en: "Mouth Only",
            de: "Nur Mund",
            es: "Solo Boca",
            fr: "Bouche Uniquement",
            it: "Solo Bocca"
        ),
        "studio.opt.restorer.codeformer": (
            tr: "CodeFormer (512px • En Dengeli)",
            en: "CodeFormer (512px • Best Balance)",
            de: "CodeFormer (512px • Beste Balance)",
            es: "CodeFormer (512px • Más Equilibrado)",
            fr: "CodeFormer (512px • Meilleur Équilibre)",
            it: "CodeFormer (512px • Più Bilanciato)"
        ),
        "studio.opt.restorer.gpen1024": (
            tr: "GPEN-BFR 1024 (Ultra HD)",
            en: "GPEN-BFR 1024 (Ultra HD)",
            de: "GPEN-BFR 1024 (Ultra HD)",
            es: "GPEN-BFR 1024 (Ultra HD)",
            fr: "GPEN-BFR 1024 (Ultra HD)",
            it: "GPEN-BFR 1024 (Ultra HD)"
        ),
        "studio.opt.restorer.restoreformer": (
            tr: "RestoreFormer++ (Doğal Doku)",
            en: "RestoreFormer++ (Natural Texture)",
            de: "RestoreFormer++ (Natürliche Textur)",
            es: "RestoreFormer++ (Textura Natural)",
            fr: "RestoreFormer++ (Texture Naturelle)",
            it: "RestoreFormer++ (Texture Naturale)"
        ),
        "studio.opt.restorer.gpen512": (
            tr: "GPEN-BFR 512 (Hızlı CoreML)",
            en: "GPEN-BFR 512 (Fast CoreML)",
            de: "GPEN-BFR 512 (Schnelles CoreML)",
            es: "GPEN-BFR 512 (CoreML Rápido)",
            fr: "GPEN-BFR 512 (CoreML Rapide)",
            it: "GPEN-BFR 512 (CoreML Veloce)"
        ),
        "studio.opt.restorer.keep": (
            tr: "KEEP (Video-Aware MPS)",
            en: "KEEP (Video-Aware MPS)",
            de: "KEEP (Video-Aware MPS)",
            es: "KEEP (Video-Aware MPS)",
            fr: "KEEP (Video-Aware MPS)",
            it: "KEEP (Video-Aware MPS)"
        ),
        "studio.opt.restorer.gfpgan": (
            tr: "GFPGAN v1.4 (CoreML)",
            en: "GFPGAN v1.4 (CoreML)",
            de: "GFPGAN v1.4 (CoreML)",
            es: "GFPGAN v1.4 (CoreML)",
            fr: "GFPGAN v1.4 (CoreML)",
            it: "GFPGAN v1.4 (CoreML)"
        ),
        "studio.opt.restorer.none": (
            tr: "Kapalı",
            en: "Off",
            de: "Aus",
            es: "Desactivado",
            fr: "Désactivé",
            it: "Disattivo"
        ),
        "studio.opt.encoder.h264": (
            tr: "H.264 Hardware (VideoToolbox)",
            en: "H.264 Hardware (VideoToolbox)",
            de: "H.264 Hardware (VideoToolbox)",
            es: "H.264 Hardware (VideoToolbox)",
            fr: "H.264 Matériel (VideoToolbox)",
            it: "H.264 Hardware (VideoToolbox)"
        ),
        "studio.opt.encoder.hevc": (
            tr: "HEVC / H.265 (VideoToolbox)",
            en: "HEVC / H.265 (VideoToolbox)",
            de: "HEVC / H.265 (VideoToolbox)",
            es: "HEVC / H.265 (VideoToolbox)",
            fr: "HEVC / H.265 (VideoToolbox)",
            it: "HEVC / H.265 (VideoToolbox)"
        ),
    ]
}
