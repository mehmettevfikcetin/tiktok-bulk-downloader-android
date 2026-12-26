<img src="assets/icon/app_icon.png" alt="" width="96" />

# TikTok Bulk Downloader

> TikTok koleksiyonlarını toplu indiren, başka sitelerin videolarını da indirebilen Android uygulaması.

[![Platform](https://img.shields.io/badge/platform-Android%207.0%2B-3DDC84?logo=android&logoColor=white)](#requirements--gereksinimler)
[![Built with Flutter](https://img.shields.io/badge/built%20with-Flutter-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Python via Chaquopy](https://img.shields.io/badge/python-Chaquopy%203.12-3776AB?logo=python&logoColor=white)](https://chaquo.com/chaquopy/)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg)](LICENSE)
[![Latest Release](https://img.shields.io/github/v/release/mehmettevfikcetin/tiktok-bulk-downloader-android?label=latest&color=blue)](../../releases/latest)

---

## Screenshots / Ekran Görüntüleri

<p align="center">
  <img src="docs/screenshots/01-onboarding.png" alt="İlk açılıştaki alıştırma" width="22%" />
  <img src="docs/screenshots/02-home.png" alt="İndirilen videoların kapakları renkleniyor" width="22%" />
  <img src="docs/screenshots/03-cookie.png" alt="İsteğe bağlı TikTok girişi" width="22%" />
  <img src="docs/screenshots/04-settings.png" alt="Ayarlar, koyu tema" width="22%" />
</p>

---

## Features / Özellikler

- 📥 **Koleksiyon indirme** — TikTok profil veya koleksiyon bağlantısından tüm videoları tek seferde sıraya alır; istemediklerinizin işaretini kaldırabilirsiniz.
- 📤 **TikTok'tan paylaşma** — TikTok'ta **Paylaş**'a dokunup bu uygulamayı seçin; bağlantı kendiliğinden getirilir.
- 🌐 **Başka siteler** — YouTube, Instagram, X, Facebook, Pinterest ve yt-dlp'nin tanıdığı daha pek çok sitenin herkese açık videoları da aynı yolla iner. Bkz. [hangi siteler çalışır?](#hangi-siteler)
- 🎞️ **Kalite seçimi** — Videolar sitenin verdiği en yüksek kalitede iner (YouTube'da 4K ve üstü dahil). Daha küçük dosyalar için **Başlat**'ın yanındaki düğmeden daha düşük bir kalite seçin; tek videoda dosya boyutları da görünür.
- 🖼️ **Fotoğraf gönderileri** — TikTok'ta gönderideki bütün resimler tam boyutta kaydedilir (müzik kaydedilmez).
- ⏭️ **Akıllı atlama** — Daha önce indirilmiş videoları otomatik olarak tespit eder ve tekrar indirmez. Tek bir videoyu başka bir kalitede isterseniz onu da indirir.
- 🔔 **Arka planda indirme** — Foreground service ile uygulama kapalıyken bile indirmeye devam eder.
- 🔑 **Hesapsız ya da hesapla** — Herkese açık videolar, fotoğraflar ve profiller için giriş gerekmez. Özel içerikler için uygulamanın içinden TikTok'a giriş yapın.
- ⏯️ **Duraklatma ve sürdürme** — Liste telefonda saklanır; duraklatsanız da uygulama ya da telefon kapansa da açıp kaldığınız yerden sürdürün. Yarım kalan video baştan inmez. Başarısız olanlar tek dokunuşla yeniden denenir. Biten liste uygulama yeniden açıldığında kalkar; **Temizle** ile hemen de kaldırabilirsiniz. İndirilen dosyalara dokunulmaz.
- 📶 **Kopmalara dayanıklı** — İnternet kesilince bekler ve bağlantı gelince kaldığı yerden sürdürür; TikTok art arda reddederse kuyruğu durdurur.
- 🔄 **Tek dokunuşla güncelleme** — Yeni sürüm çıkınca ana ekranda görünür; **Güncelle**'ye dokunmanız yeterli. Uygulama yeni sürümü GitHub'dan indirir, doğrular ve kurar. Girişiniz, ayarlarınız ve listeniz yerinde kalır, süren indirme kaldığı yerden devam eder. Bkz. [güncelleme](#guncelleme)
- 🔧 **Kendini güncelleyen motor** — Siteler değişince indirmeler bozulmasın diye yt-dlp günde bir kez denetlenip güncellenir; bir site okunamazsa hemen yenisine bakılır ve yeniden denenir. Yeni APK beklemek gerekmez.
- 👆 **Dokunarak öğrenme** — İlk açılışta paylaşma, seçme ve indirme gerçek ekranın üstünde denenir; **Ayarlar → Nasıl kullanılır?** ile tekrar açılır.
- 🎨 **Açık ve koyu tema, tablet ve yan ekran düzeni** — Geniş ekranda bağlantı solda, videolar sağda durur.
- 🔊 **Ses ve titreşim** — Seçerken, başlarken ve bitince haber verir; ikisi de ayarlardan kapatılır, telefon sessizdeyse ses çıkmaz.
- 🌍 **Türkçe / İngilizce dil desteği** — Uygulama Türkçe açılır; ilk ekrandan veya ayarlardan İngilizceye geçilebilir.

---

## Requirements / Gereksinimler

- **Android 7.0+** (API 24 ve üzeri)
- **arm64 (64-bit ARM) cihaz** — 2016 ve sonrası neredeyse tüm telefonlar ve tabletlerin çoğu

> 32-bit (`armeabi-v7a`) ve x86 cihazlar desteklenmez. Chaquopy gömülü Python 3.12 yalnızca `arm64-v8a` üzerinde çalışır.

---

## ⚠️ Güncelleme Notları / Update Notes

**v1.0.0 → v1.1.0**

> **TR:** v1.0.0'dan güncelleme yapıyorsanız: Önce mevcut uygulamayı silin, ardından yeni APK'yı kurun. Bu yalnızca bu seferlik gereklidir.
>
> **EN:** Upgrading from v1.0.0: You must uninstall the existing app first, then install the new APK. This is only required for this update.

---

## Installation / Kurulum

1. APK'yı [Releases sayfasından](../../releases/latest) indirin (`tiktok-bulk-downloader-arm64-vX.Y.Z.apk`).
2. Android **Ayarlar → Uygulamalar → Özel uygulama erişimi → Bilinmeyen uygulamaları yükle** yolunu izleyip indirdiğiniz tarayıcıya (örn. Chrome, Firefox) **"Bilinmeyen kaynaklardan yükle"** iznini açın.
3. İndirilen APK dosyasına dokunup **Yükle** seçeneğine basın.
4. Uygulamayı açın; TikTok'a giriş yapın ya da **Girişsiz devam et**'e dokunun.

<a id="guncelleme"></a>
### Updating / Güncelleme

Uygulama açılınca (açık kaldıysa birkaç saatte bir) yeni sürüm var mı diye GitHub'a bakar. Elle bakmak için **Ayarlar → TikTok İndirici** satırına dokunun.

1. **Güncelle**'ye dokunun. İlk seferde Android sizden bir kerelik izin ister: açılan sayfada **Bu kaynaktan izin ver**'i açıp geri dönün.
2. Android 12 ve üzerinde kurulum genellikle soru sormadan olur: uygulama kapanır, gelen bildirime dokununca kaldığınız yerden devam eder. Daha eski sürümlerde ya da telefon izin vermezse Android'in kendi kurulum ekranı açılır; orada **Güncelle**'ye, bitince **Aç**'a dokunun.

Google Play Protect yeni çıkan bir sürümü tanımadığı için taramak isteyebilir. Uygulamayı silip yeniden kurmayın: girişiniz ve indirme geçmişiniz silinir.

---

## TikTok Login / TikTok Girişi

Herkese açık içerikler için giriş gerekmez. Özel hesaplar ve koleksiyonlar için **TikTok'a giriş yap**'a dokunun (ilk ekranda, boş listede ve **Ayarlar**'da bulunur). TikTok'un kendi giriş sayfası açılır; telefon, e-posta veya kullanıcı adıyla girin. Google, Facebook ve Apple ile giriş uygulama içinde çalışmayabilir.

Bu yol sizde çalışmazsa girişinizi bir tarayıcıdan da aktarabilirsiniz:

1. **Firefox Android**'i Play Store'dan kurun.
2. Firefox içinde **Ayarlar → Eklentiler** kısmından **"cookies.txt"** (Lennon Hill tarafından) eklentisini yükleyin.
3. Firefox üzerinden `tiktok.com` adresine gidin ve TikTok hesabınızla **giriş yapın**.
4. Adres çubuğunun yanındaki eklenti simgesine dokunup, **`cookies.txt` dosyasını dışa aktarın** (cihazınızın "İndirilenler" klasörüne kaydedilir).
5. Uygulamada **Ayarlar → cookies.txt içe aktar** ile az önce kaydettiğiniz dosyayı seçin.

> Uygulama şifrenizi görmez ve saklamaz; yalnızca oturum bilgisini (çerezleri) tutar. Bu dosya, uygulamanın diğer uygulamalara kapalı özel alanında tutulur (ayrıca şifrelenmez) ve telefon yedeklerine dahil edilmez. Yalnızca TikTok'a yapılan isteklerde kullanılır. **Ayarlar → Giriş bilgisini sil** ile silebilirsiniz.

---

## FAQ / Sıkça Sorulan Sorular

**Neden Google Play Store'da yok?**
TikTok ile ilgili indirme uygulamaları Play Store'da kısa süre içinde kaldırılıyor. Bu nedenle uygulama yalnızca GitHub Releases üzerinden APK olarak dağıtılıyor.

**APK güvenli mi?**
Tüm kaynak kod açıktır ve her sürüm GitHub Actions üzerinde otomatik derlenip imzalanır. APK'ları daima resmi [Releases sayfasından](../../releases/latest) indirin — üçüncü taraf sitelere güvenmeyin. Uygulama dışarıdan yalnızca iki şey indirip kullanır, ikisinin de SHA-256 özetini doğrular: bu sayfadaki yeni sürümleri (Android ayrıca aynı anahtarla imzalanmamış bir sürümü kurmaz) ve yt-dlp'nin resmi PyPI paketini. Yt-dlp için günde bir kez ve bir site okunamadığında yenisi var mı diye bakar, açılmayan bir sürümü atıp öncekiyle devam eder.

**"Giriş gerektiriyor" hatası alıyorum.**
İçerik özel olabilir ya da TikTok girişi zamanla geçersiz hale gelmiş olabilir. **Ayarlar → TikTok'a giriş yap** ile, içeriğe erişimi olan hesapla yeniden giriş yapın.

<a id="hangi-siteler"></a>
**Hangi siteler çalışır?**
Uygulama önce TikTok için yapıldı; indirmeyi yapan [yt-dlp ise yüzlerce siteyi tanır](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md). Aralık 2026'da herkese açık videolarla denenenler: YouTube (video, Shorts, oynatma listesi, kanal), Instagram, X, Facebook, Pinterest, Bluesky, Twitch kayıtları, Streamable, Bilibili ve SoundCloud (ses).

Çalışmayanlar: giriş isteyen içerikler (uygulama yalnızca TikTok'a giriş yapabilir), canlı yayınlar, Netflix gibi kopya korumalı siteler ve uygulamaları reddeden siteler (denenenlerden Reddit, Vimeo, Dailymotion, Rumble, 9GAG).

**x86 veya 32-bit cihazımda neden çalışmıyor?**
Uygulama, Python yorumlayıcısını cihazda çalıştırmak için Chaquopy kullanır. Chaquopy Python 3.12 yalnızca `arm64-v8a` cihazları destekler. Eski (pre-2016) 32-bit ARM ve x86 emülatörler/cihazlar desteklenmez.

**İndirilen videolar nereye kaydediliyor?**
Tüm videolar ve resimler (Dosyalar -> Download -> TikTok Downloader) bu klasöre kaydedilir.

---

## Building from Source

For developers who want to build the APK locally.

**Prerequisites**
- Flutter 3.41.4 (another version works too, but this is the one that releases are built with)
- Android SDK with API 35 + NDK
- JDK 17
- Python 3.12

**Quick start**

```powershell
flutter pub get
flutter run                # debug build on a connected device
```

**Tests**

```powershell
flutter test
pip install -r android/app/requirements.txt
python -m unittest discover -s test/python
```

**Release build (signed)**

1. Generate a keystore outside the repo with `keytool -genkeypair`.
2. Create `android/key.properties` (gitignored):

   ```
   storeFile=C:\\path\\to\\keystore.jks
   storePassword=<store password>
   keyAlias=upload
   keyPassword=<key password>
   ```

3. Build the arm64 APK:

   ```powershell
   flutter build apk --release --target-platform android-arm64 -PtargetAbi=arm64-v8a
   ```

> **Why not `--split-per-abi`?** Chaquopy requires `ndk.abiFilters` to be set in `defaultConfig`, which is incompatible with the `splits.abi` block injected by Flutter's `--split-per-abi`. Scoping to a single ABI via `--target-platform` + `-PtargetAbi=...` is the supported workaround.

**CI**

- [check.yml](.github/workflows/check.yml) analyzes, tests and builds every pull request and every push to `main`.
- [release.yml](.github/workflows/release.yml) does the same for a tag matching `v*.*.*`, then publishes a signed APK to a new GitHub Release.

**Making a release**

1. Put the newest [yt-dlp](https://pypi.org/project/yt-dlp/) into [requirements.txt](android/app/requirements.txt).
2. Raise both parts of `version` in `pubspec.yaml`, e.g. `1.2.3+6` → `1.2.4+7`.
3. Push a tag with the same version, e.g. `v1.2.4`.

Versions are pinned so that a build does not change on its own: packages in `pubspec.lock`, yt-dlp in `requirements.txt`, and Flutter, Java and Python in [.github/actions/setup](.github/actions/setup/action.yml).

---

## License / Lisans

Bu proje [MIT Lisansı](LICENSE) ile lisanslanmıştır.
This project is licensed under the [MIT License](LICENSE).

### Third-party software / Üçüncü taraf yazılımlar

The APK contains / APK şunları içerir:

| | Licence / Lisans | Source / Kaynak |
|---|---|---|
| [FFmpeg](https://ffmpeg.org) 7.1 (unmodified, run as a separate program) | [LGPL 2.1 or later](https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html) | [n7.1.1-13-g4991c1ec92](https://github.com/FFmpeg/FFmpeg/commit/4991c1ec92), built by [ffmpeg-android-build](https://github.com/yearsyan/ffmpeg-android-build) |
| [yt-dlp](https://github.com/yt-dlp/yt-dlp) | [Unlicense](https://github.com/yt-dlp/yt-dlp/blob/master/LICENSE) | [PyPI](https://pypi.org/project/yt-dlp/) |
| [PyCryptodome](https://www.pycryptodome.org) 3.21 | [BSD 2-Clause, public domain](https://github.com/Legrandin/pycryptodome/blob/master/LICENSE.rst) | [PyPI](https://pypi.org/project/pycryptodomex/), built by [Chaquopy](https://chaquo.com/pypi-13.1/pycryptodomex/) |
| [Rubik](https://github.com/googlefonts/rubik) font | [SIL OFL 1.1](assets/fonts/OFL.txt) | [Google Fonts](https://fonts.google.com/specimen/Rubik) |
| [Python](https://www.python.org) 3.12 | [PSF](https://docs.python.org/3.12/license.html) | [Chaquopy](https://github.com/chaquo/chaquopy) (MIT) |

---

## Disclaimer / Sorumluluk Reddi

**TR.** Bu uygulama yalnızca kişisel kullanım amaçlıdır — indirme hakkına sahip olduğunuz içerikleri indirmek için kullanın. TikTok'un ve öteki sitelerin hizmet şartlarına ve içerik üreticilerinin haklarına saygı gösterin. Uygulamanın kötüye kullanımından geliştirici sorumlu tutulamaz.

**EN.** This tool is for personal use only — download content you have the right to download. Respect the terms of service of TikTok and the other sites, and creators' rights. The maintainer is not responsible for misuse.
