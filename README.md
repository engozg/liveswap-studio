<div align="center">

<img src="docs/assets/hero-banner.png" alt="LiveSwap Studio Banner" width="100%" />

# LiveSwap Studio

**Apple Silicon macOS için %100 Yerel, Bulutsuz ve Ücretsiz Gerçek Zamanlı AI Sanal Kamera, Yüz Değiştirme & Restyle Stüdyosu**

[![Platform](https://img.shields.io/badge/macOS-14.0%2B%20Apple%20Silicon-06B6D4?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/engozg/liveswap-studio/releases/latest)
[![App Size](https://img.shields.io/badge/Native%20App-49%20MB%20(Swift%2FAppKit)-10B981?style=for-the-badge)](#öne-çıkan-özellikler)
[![Privacy](https://img.shields.io/badge/Bulut%20%2F%20Kredi-SIFIR%20(%25100%20Yerel)-7C3AED?style=for-the-badge)](#neden-liveswap-studio)
[![Languages](https://img.shields.io/badge/Diller-6%20(TR%2FEN%2FDE%2FES%2FFR%2FIT)-0EA5E9?style=for-the-badge)](#çoklu-dil-desteği-6-dil)
[![Release](https://img.shields.io/badge/Release-v1.1.0%20(.dmg%20%2F%20.zip)-F43F5E?style=for-the-badge)](https://github.com/engozg/liveswap-studio/releases/latest)

[Arayüz Vitrini](#arayüz-vitrini) • [Akış Mimarisi](#uçtan-uca-canlı-akış-mimarisi) • [9 Yerel Stil](#yerel-stil-transferi-restyle) • [Sanal Kamera](#sanal-kamera-ve-çok-kanallı-kayıt) • [Kurulum](#derleme-ve-kurulum)

</div>

---

> [!IMPORTANT]
> **Sıfır Bulut, Sıfır Telemetri, Sınırsız Kullanım:** Ücretli bulut tabanlı kameraların aksine LiveSwap Studio kamera akışınızı ve referans yüz fotoğraflarınızı asla cihaz dışına göndermez. Tüm AI çıkarımı Apple M serisi **CoreML (GPU + ANE)** üzerinde yerelde çalışır.

## Arayüz Vitrini

<p align="center">
  <img src="docs/assets/live-ui-preview.png" alt="LiveSwap Studio Canlı Kamera Arayüzü" width="100%" />
</p>

## Neden LiveSwap Studio?

| Karşılaştırma | Bulut SaaS Kamera Araçları | LiveSwap Studio (`v1.0.0`) |
| :--- | :---: | :---: |
| **Gizlilik & Veri Akışı** | Kamera akışı ve yüzler harici sunucuya gider | **%100 Çevrimdışı (0 bayt dış ağ)** |
| **Kullanım Maliyeti** | Saniye başı kredi / abonelik | **Tamamen ücretsiz ve sınırsız** |
| **Paket Boyutu & Arayüz** | Ağır Electron kabuğu (`~327 MB`) | **49 MB Native Swift / AppKit** |
| **Swapper & Oklüzyon** | Tek kapalı bulut modeli | **8 yerel motor** + `BiSeNet`/`XSeg` + `Poisson` + `One-Euro` |
| **Stil & Kayıt** | Ayrı bulut modu gerektirir | **9 yerel `Restyle` (~4 ms)** + **3-kanal VideoToolbox MP4** |
| **Arayüz Dili** | Tek dil / yeniden başlatma | **6 Dil anlık geçiş (`TR • EN • DE • ES • FR • IT`)** |

---

## Çoklu Dil Desteği (6 Dil)

Üst araç çubuğundaki `🌐` seçiciden veya macOS üst menü çubuğundaki **Dil / Language** menüsünden uygulamayı yeniden başlatmadan anlık geçiş yapabilirsiniz (sistem dili otomatik algılanır):

🇹🇷 **Türkçe (`TR`)** • 🇬🇧 **English (`EN`)** • 🇩🇪 **Deutsch (`DE`)** • 🇪🇸 **Español (`ES`)** • 🇫🇷 **Français (`FR`)** • 🇮🇹 **Italiano (`IT`)**

---

## Uçtan Uca Canlı Akış Mimarisi

<p align="center">
  <img src="docs/assets/virtual-cam-flow.png" alt="LiveSwap Studio Canlı Sanal Kamera Akışı" width="100%" />
</p>

```mermaid
flowchart LR
    CAM["AVCaptureSession\n32BGRA + AAC Mikrofon"] -->|Backpressure: In-Flight Drop| WS["WebSocket /live/ws\nLSF1 (16B) / LSR1 (28B)"]
    WS --> DET["YuNet / Buffalo-L\nCoreML CPUAndGPU (2.8 ms)"]
    DET --> SWP["SimSwap 512 / InSwapper 128\nHyperSwap / AlphaFace (ANE)"]
    SWP --> MSK["BiSeNet + XSeg + Cilt LAB\nTers-Afin Poisson Harmanlama"]
    MSK --> RST["9 Yerel Restyle Stili\n(OpenCV / NumPy ~4.01 ms)"]
    RST --> PRE["Canlı Önizleme + Temiz Çıkış Penceresi"]
    RST --> OBS["OBS Sanal Kamera Köprüsü\n/live/stream.mjpg (Zoom/Meet/Discord)"]
    RST --> REC["VideoToolbox MP4 Kayıt\nai.mp4 + camera.mp4 + split.mp4"]
```

---

## Öne Çıkan Özellikler

### 1. Hız ve Kalite Profilleri + 8 Swapper Motoru
- **Ultra Hızlı (30+ FPS)**: `InSwapper 128` + `YuNet (CPUAndGPU)` + `BiSeNet-18`
- **Dengeli Canlı (Önerilen)**: `SimSwap 512` + `YuNet (CPUAndGPU)` + `BiSeNet-18` + `Cilt LAB`
- **Yüksek Kalite**: `HyperSwap 1A (256)` + `Buffalo-L (CoreML Opt)` + `68→5` Landmark + `XSeg v1` + `BiSeNet-34`
- Ek motorlar: `Ghost 1 (256)`, `AlphaFace (256)`, `UniFace (256)` ve `HyperSwap 1B/1C`.
- **Ters-Afin Poisson Harmanlama**: Işık ve cilt tonunu yüz kenarını titretmeden ortama yedirir.

### 2. Sürükle-Bırak Referans Yüz Kütüphanesi
- Referans fotoğrafları (çoklu açı destekli) doğrudan pencereye sürükleyip bırakabilirsiniz.
- Profiller yerel olarak `~/Library/Application Support/LiveSwapStudio/references/` dizininde saklanır; yayın durmadan **tek tıkla canlı yüz değiştirme** yapılır.

### 3. Yerel Stil Transferi (Restyle)
Face-Swap açıkken veya kapalıyken bağımsız çalışır ve `0%–100%` canlı yoğunluk kaydırıcısı sunar (`640×360` karede sunucu süresi **4.01 ms** ölçülmüştür):

<details>
<summary><b>9 Yerel Restyle Stilini Görüntüle</b></summary>

| Kimlik | Ad | Açıklama |
| :--- | :--- | :--- |
| `none` | Kapalı (Doğal) | Stil filtresi olmadan orijinal görüntü |
| `cinematic` | Sinematik • Teal & Orange | S-eğrisi kontrast, gölge/vurgu ayrımı ve vinyet |
| `anime` | Anime / Çizgi Film | Kenar koruyucu yumuşatma ve mürekkep çizgisi |
| `cyberpunk` | Neon Cyberpunk | Camgöbeği gölgeler, macenta vurgular ve neon parlama |
| `noir` | Film Noir (Siyah-Beyaz) | CLAHE yüksek kontrastlı monokrom ve vinyet |
| `oil_paint` | Yağlı Boya | Sanatsal fırça dokusu ve yumuşak renk geçişleri |
| `studio_portrait` | Stüdyo Portre | Cilt yumuşatma, sıcak key-light dokunuşu ve netlik |
| `vintage_35mm` | 35mm Retro Film | Yükseltilmiş siyahlar, sıcak vurgular, soğuk gölgeler |
| `sketch` | Karakalem Eskiz | Yüksek ayrıntılı çizim ve tonlama efekti |

</details>

---

## Sanal Kamera ve Çok Kanallı Kayıt

- **Temiz Çıkış Penceresi**: Düğme/HUD içermeyen `16:9` GPU çıkış penceresi (OBS Pencere Yakalama veya harici ekran için).
- **OBS Sanal Kamera Köprüsü** (`Zoom` / `Google Meet` / `Discord`): Yerleşik `http://127.0.0.1:8795/live/stream.mjpg?mode=ai` yerel akışını veya Temiz Çıkış Penceresini Apple-imzalı `OBS Virtual Camera` üzerinden tüm toplantı uygulamalarına aktarır.
- **VideoToolbox Çok Kanallı Kayıt (`~/Movies/LiveSwapStudio/`)**: Apple donanım `H.264` veya `HEVC` + `AAC` mikrofon sesi ile `Yalnız AI`, `Yalnız Ham`, `Yan Yana Bölünmüş` veya **eşzamanlı 3 ayrı MP4 (`ai.mp4` + `camera.mp4` + `split.mp4`)** kaydeder; tek tıkla anlık `.png` fotoğraf yakalar.

<details>
<summary><b>İkili WebSocket (`LSF1`/`LSR1`) Çerçeve Protokolü & Yerleşik CMIOExtension İmzalama</b></summary>

- **İstek Başlığı (`LSF1` — 16 bayt little-endian)**: `magic(4s)` + `flags(uint32: 0=JPEG, 1=BGRA)` + `width(uint32)` + `height(uint32)` + kare verisi.
- **Yanıt Başlığı (`LSR1` — 28 bayt little-endian)**: `magic(4s)` + `flags(uint32)` + `width(uint32)` + `height(uint32)` + `elapsed_ms(float32)` + `swapped_faces(uint32)` + `fps(float32)` + JPEG çıkışı.
- **Clean-Room `CMIOExtension` Hedefi (`CameraExtension/`)**: Ücretli Apple Developer Program Team ID sahibiyseniz `CameraExtension/` içindeki standart `CMIOExtensionProviderSource` + Sink/Source uzantısını kendi sertifikanızla imzalayıp doğrudan sistem kamerası olarak etkinleştirebilirsiniz ([imzalama kılavuzu](CameraExtension/README_CMIO_SIGNING.md)).

</details>

---

## Derleme ve Kurulum

### Hazır Kurulum (Önerilen)
[v1.1.0 Releases](https://github.com/engozg/liveswap-studio/releases/latest) sayfasından **`LiveSwap-Studio-v1.1.0-macOS-arm64.dmg`** veya **`.zip`** dosyasını indirin.

### Kaynaktan Derleme

```bash
# 1. Paylaşımlı AI arka ucu için FaceForgeStudio ile yan yana klonlayın
git clone https://github.com/engozg/faceforge-studio.git FaceForgeStudio
git clone https://github.com/engozg/liveswap-studio.git LiveSwapStudio

# 2. Swift birim testlerini çalıştırın ve /Applications/LiveSwap Studio.app kurun
cd LiveSwapStudio
./build_app.sh
```

**Doğrulanan Test Kapsamı:**
- Swift Çekirdek, İkili Kodek, Kamera, VideoToolbox & 6-Dil Yerelleştirme Testleri (`Tests/LiveSwapStudioTests/LiveSwapCoreTests.swift`): **8/8 geçti**
- Kod İmzalama: `codesign --verify --deep --strict` ve `plutil -lint` doğrulandı (`49 MB` uygulama paketi).
