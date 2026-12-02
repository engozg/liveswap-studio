# LiveSwap Studio

Apple Silicon macOS için %100 yerel, bulut/abonelik/telemetri gerektirmeyen gerçek zamanlı yapay zekâ sanal kamera, yüz değiştirme (`Face-Swap`) ve yerel stil transferi (`Restyle`) uygulaması.

## Özellikler

- **Sıfır Bulut, %100 Gizlilik**: Kamera akışı ve referans yüz fotoğrafları cihaz dışına çıkmaz.
- **Native macOS Stüdyo Arayüzü (`LiveSwapCore`)**: Swift/AppKit karanlık mod + glassmorphism, sürüklenebilir Önce/Sonra karşılaştırma, `AI Çıkış` / `Bölünmüş` / `Ham` canlı önizleme ve canlı `FPS / ms / Yüz` HUD göstergesi.
- **Düşük Gecikmeli İkili Akış (`LSF1/LSR1`)**: `FaceForgeStudio/backend` ile WebSocket (`/live/ws`) ve geri basınçlı kare yönetimi.
- **Çoklu Motor & CoreML Hızlandırma**: `Ultra Hızlı (InSwapper 128 + YuNet)`, `Dengeli Canlı (SimSwap 512)`, `Yüksek Kalite (HyperSwap 1A + Buffalo-L + XSeg)`, `AlphaFace 256`, `Ghost 1`, `UniFace 256` ve `Poisson Harmanlama`.
- **9 Yerel Stil Transferi (`Restyle`)**: `Sinematik`, `Anime`, `Neon Cyberpunk`, `Film Noir`, `Yağlı Boya`, `Stüdyo Portre`, `35mm Retro Film`, `Karakalem Eskiz` ve canlı yoğunluk kaydırıcısı.
- **Sanal Kamera & Çok Kanallı Kayıt**:
  - Zoom / Google Meet / Discord için **Temiz Çıkış Penceresi** + **OBS Sanal Kamera Köprüsü** (`http://127.0.0.1:8795/live/stream.mjpg`) + geliştirici imzasına hazır clean-room `CameraExtension` (`CMIOExtension`) şablonu.
  - Apple **VideoToolbox** (`H.264` / `HEVC` + AAC mikrofon sesi) ile tekli veya 3 kanallı (`ai.mp4`, `camera.mp4`, `split.mp4`) canlı kayıt ve anlık PNG yakalama.

## Derleme ve Kurulum

```bash
# Arka uç motoru ../FaceForgeStudio/backend konumundan paketlenir
./build_app.sh
```

`.app` paketi `/Applications/LiveSwap Studio.app` konumuna kurulur; `.dmg` ve `.zip` paketleri `build/` altında üretilir.
