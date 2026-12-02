# Yerleşik CoreMediaIO Sanal Kamera Uzantısı (CMIOExtension) İmzalama Kılavuzu

Bu klasör (`LiveSwapStudio/CameraExtension/`), `LiveSwap Studio` için sıfırdan yazılmış **CoreMediaIO (`CMIOExtension`)** sanal kamera uzantısının kaynak dosyalarını içerir.

## Neden Ad-Hoc İmza ile Etkinleşmez?
macOS **System Integrity Protection (SIP)** açıkken `SystemExtension` (`CMIOExtension`) uzantılarının Sistem Ayarları -> Giriş Öğeleri ve Uzantılar altından etkinleştirilebilmesi için **ücretli Apple Developer Program Team ID** + **Provisioning Profile (`com.apple.developer.system-extension.install`)** gereklidir.

## Nasıl Etkinleştirilir?
1. Apple Developer hesabınızla Xcode üzerinde `com.enginozguz.liveswap.studio` (App Group: `$(TeamIdentifierPrefix)com.enginozguz.liveswap.studio.camera` + `System Extension` yetkisi) ve `com.enginozguz.liveswap.studio.camera-extension` için **App ID + Provisioning Profile** oluşturun.
2. `CameraExtension/Info.plist` ve `CameraExtension/Entitlements.plist` dosyalarındaki `$(TeamIdentifierPrefix)` yerine kendi Apple Developer Team ID değerinizi (`TEAMID.`) yazın.
3. Uzantıyı `.systemextension` olarak derleyip `LiveSwap Studio.app/Contents/Library/SystemExtensions/` içine kopyalayın ve Developer ID Application sertifikanızla `--deep` imzalayın.

> **Not:** Developer ID olmadan da **OBS Sanal Kamera Köprüsü + Temiz Çıkış Penceresi** ile Zoom, Google Meet ve Discord'da sıfır maliyetle hemen kullanabilirsiniz!
