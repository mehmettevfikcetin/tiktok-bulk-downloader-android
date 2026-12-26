// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'TikTok İndirici';

  @override
  String updateReady(String version) {
    return 'Sürüm $version hazır';
  }

  @override
  String get updateReadySub => 'Girişiniz ve listeniz korunur.';

  @override
  String updateReadySubSize(int size) {
    return '$size MB. Girişiniz ve listeniz korunur.';
  }

  @override
  String get updateAction => 'Güncelle';

  @override
  String updateDownloading(String version, int percent) {
    return 'Sürüm $version iniyor: %$percent';
  }

  @override
  String updateInstalling(String version) {
    return 'Sürüm $version kuruluyor';
  }

  @override
  String get updateInstallingSub =>
      'Uygulama birazdan kapanır. Bildirime ya da simgesine dokununca kaldığınız yerden devam eder.';

  @override
  String get updateFailedDownload =>
      'Yeni sürüm indirilemedi. İnternet bağlantınızı kontrol edin; indirme kaldığı yerden sürer.';

  @override
  String get updateFailedSpace =>
      'Yeni sürüm için telefonda yer yok. Biraz yer açıp yeniden deneyin.';

  @override
  String get updateFailedInstall =>
      'Kurulum açılamadı. Yeni sürümü sayfasından indirip kurabilirsiniz; uygulamayı silmeyin.';

  @override
  String get updatePage => 'Sürüm sayfası';

  @override
  String get updatePermissionTitle => 'Bir kerelik izin';

  @override
  String get updatePermissionBody =>
      'Android, uygulamanın kendini güncellemesi için sizden izin istiyor. Açılan sayfada \"Bu kaynaktan izin ver\"i açıp geri dönün.';

  @override
  String get updateNotAllowed =>
      'İzin verilmedi. İzin vermeden uygulama kendini güncelleyemez.';

  @override
  String appVersionSub(String version) {
    return 'Sürüm $version. Yenisine bakmak için dokunun.';
  }

  @override
  String get appUpToDate => 'En yeni sürümü kullanıyorsunuz.';

  @override
  String get updateCheckFailed =>
      'Yeni sürüme bakılamadı. İnternet bağlantınızı kontrol edin.';

  @override
  String get later => 'Daha sonra';

  @override
  String get logIn => 'TikTok\'a giriş yap';

  @override
  String get logInShort => 'Giriş yap';

  @override
  String get logInSub => 'TikTok\'un kendi sayfasında; şifreniz saklanmaz';

  @override
  String get loggedIn => 'Giriş yapıldı.';

  @override
  String get goOnWithoutLogin => 'Girişsiz devam et';

  @override
  String get loginLater => 'Sonradan Ayarlar\'dan giriş yapabilirsiniz.';

  @override
  String get loginWithFile => 'Başka yol: cookies.txt dosyası içe aktar';

  @override
  String get onboardingStep1Title => 'Android için Firefox\'u yükleyin';

  @override
  String get onboardingStep1Body =>
      'Android\'de Chrome eklentileri desteklemediği için Firefox\'a ihtiyacınız var.';

  @override
  String get openPlayStore => 'Play Store\'u Aç';

  @override
  String get onboardingStep2Title => 'cookies.txt eklentisini yükleyin';

  @override
  String get onboardingStep2Body =>
      'Eklentiyi Firefox\'a manuel olarak eklemek için:\n1. Firefox\'ta sağ üstteki üç noktaya (⋮) dokunun\n2. \'Uzantılar\' seçeneğine dokunun\n3. En alta kaydırın, \'Daha fazla uzantı bul\'a dokunun\n4. Arama kutusuna \'cookies.txt\' yazın\n5. Çıkan eklentiye dokunun, \'Firefox\'a Ekle\' butonuna basın\n6. İzinleri kabul edin';

  @override
  String get openAddonPage => 'Firefox\'ta Eklenti Sayfasını Aç';

  @override
  String get onboardingStep3Title => 'Çerezlerinizi dışa aktarın';

  @override
  String get onboardingStep3Body =>
      'Cookies.txt dosyasını dışa aktarmak için:\n1. Firefox\'ta TikTok\'a giriş yapın\n2. Sağ üstteki üç noktaya (⋮) dokunun, \'Uzantılar\'a dokunun\n3. Listeden \'cookies.txt\' eklentisine dokunun\n4. Açılan ekranda \'Current Site\' satırındaki \'Download\' butonuna basın\n5. İndirme başlamazsa: telefondaki son uygulamalar ekranına çıkın (görev yöneticisi), ardından Firefox\'a tekrar dokunun — indirme paneli otomatik olarak gelecektir\n6. İndirilen .txt dosyasını bir yere kaydedin, sonraki adımda içe aktaracaksınız';

  @override
  String get importing => 'İçe aktarılıyor…';

  @override
  String get importCookieFile => 'Çerez Dosyasını İçe Aktar';

  @override
  String couldNotOpenUrl(String url) {
    return '$url açılamadı';
  }

  @override
  String get noFileSelected => 'Dosya seçilmedi.';

  @override
  String importFailed(String error) {
    return 'İçe aktarma başarısız: $error';
  }

  @override
  String get cookiesOkNoAge => 'Giriş yapıldı';

  @override
  String cookiesOkWithAge(int days) {
    return 'Giriş yapıldı (${days}g)';
  }

  @override
  String get cookiesAgingNoAge => 'Giriş eskiyor';

  @override
  String cookiesAgingWithAge(int days) {
    return 'Giriş eskiyor (${days}g)';
  }

  @override
  String get cookiesExpiredNoAge =>
      'Giriş eski — sorun olursa yeniden giriş yapın';

  @override
  String cookiesExpiredWithAge(int days) {
    return 'Giriş eski (${days}g) — sorun olursa yeniden giriş yapın';
  }

  @override
  String get noCookiesImported => 'Giriş yapılmadı';

  @override
  String get notificationsDenied =>
      'Bildirimler reddedildi. İndirmeler yine de çalışacak ancak ilerleme bildirim çekmecesinde gösterilmeyecek.';

  @override
  String failedToStartDownloads(String error) {
    return 'İndirmeler başlatılamadı: $error';
  }

  @override
  String cancelFailed(String error) {
    return 'İptal başarısız: $error';
  }

  @override
  String get reimportCookieTitle => 'cookies.txt içe aktar';

  @override
  String get reimportCookieSubtitle => 'Girişi bir tarayıcıdan alır';

  @override
  String get openSettingsAction => 'Ayarları Aç';

  @override
  String get cookiesImported => 'Çerezler içe aktarıldı.';

  @override
  String reimportFailed(String error) {
    return 'Yeniden içe aktarma başarısız: $error';
  }

  @override
  String get settingsTooltip => 'Ayarlar';

  @override
  String get singleVideoNotice =>
      'Bu bağlantı tek bir gönderiye ait. Toplu indirmek için bir koleksiyonun ya da profilin bağlantısını kullanın.';

  @override
  String get noVideosFoundTitle => 'Video bulunamadı';

  @override
  String get noVideosFoundBody =>
      'Bu bağlantıda video bulunamadı. Liste özelse ya da bir koleksiyonsa TikTok\'a giriş yapmanız gerekebilir.';

  @override
  String get noVideosYetTitle => 'Bir video bağlantısıyla başlayın';

  @override
  String get noVideosYetBody =>
      'TikTok\'ta Paylaş\'a dokunup TikTok Downloader\'ı seçin ya da bir bağlantı yapıştırın. Profil ve koleksiyonlar da olur, YouTube ve Instagram gibi başka siteler de.';

  @override
  String get urlInputLabel => 'Video bağlantısı';

  @override
  String get urlInputHint => 'https://www.tiktok.com/@kullanici/collection/…';

  @override
  String get fetchLinks => 'Bağlantıları Getir';

  @override
  String get fetchConnecting => 'Bağlanılıyor…';

  @override
  String fetchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count video bulundu…',
    );
    return '$_temp0';
  }

  @override
  String get sharedLinkWaits =>
      'Bağlantı alındı. Şu anki liste bitince ya da iptal edilince Bağlantıları Getir\'e dokunun.';

  @override
  String videosFetched(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total video alındı',
    );
    return '$_temp0';
  }

  @override
  String doneOverTotal(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String startButton(int total) {
    return 'Başlat ($total)';
  }

  @override
  String get pause => 'Duraklat';

  @override
  String get stopping => 'Durduruluyor…';

  @override
  String get cancel => 'İptal';

  @override
  String retryAllFailed(int count) {
    return 'Başarısızları Dene ($count)';
  }

  @override
  String get selectAll => 'Tümünü seç';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected/$total seçili';
  }

  @override
  String get errorCopiedToClipboard => 'Hata panoya kopyalandı';

  @override
  String get retry => 'Yeniden Dene';

  @override
  String get resume => 'Devam Et';

  @override
  String queueStopped(String reason) {
    return 'İndirme durduruldu, kalan videolar denenmedi. $reason';
  }

  @override
  String get copy => 'Kopyala';

  @override
  String get viewFullError => 'Tüm hatayı görüntüle';

  @override
  String get errorScreenTitle => 'Hata';

  @override
  String get unknownError => 'Bilinmeyen hata';

  @override
  String get errorBadCookies => 'Giriş bilgisi okunamadı. Yeniden giriş yapın.';

  @override
  String get errorNetwork =>
      'İnternet bağlantısı kurulamadı. Bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get errorLoginRequired =>
      'Bu içerik özel ya da giriş gerektiriyor. Erişimi olan bir hesapla giriş yapın.';

  @override
  String get errorNotFound =>
      'İçerik bulunamadı. Silinmiş olabilir ya da bağlantı hatalı.';

  @override
  String get errorRegionBlocked =>
      'Site bu içeriği vermiyor. Silinmiş ya da bulunduğunuz bölgede veya ağda engelli olabilir.';

  @override
  String get errorRejected =>
      'TikTok isteği reddetti. Biraz bekleyip tekrar deneyin; sorun sürerse yeniden giriş yapın.';

  @override
  String get errorUnsupported =>
      'Bu bağlantı desteklenmiyor. Videonun kendi sayfasının bağlantısını deneyin.';

  @override
  String get errorExtractionFailed =>
      'TikTok sayfası okunamadı. Yeniden giriş yapın ya da biraz sonra deneyin; motor kendiliğinden güncellenir.';

  @override
  String get errorSaveFailed =>
      'Video indirildi ama cihaza kaydedilemedi. Boş alanınızı kontrol edin.';

  @override
  String get errorUpdateFailed =>
      'Motor güncellenemedi. İnternet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String errorUnexpected(String detail) {
    return 'Beklenmeyen hata: $detail';
  }

  @override
  String get sectionCookies => 'TikTok girişi';

  @override
  String get sectionDownloadLocation => 'İndirme konumu';

  @override
  String get sectionAbout => 'Hakkında';

  @override
  String get sectionAppearance => 'Görünüm';

  @override
  String get reimportCookiesItem => 'cookies.txt içe aktar';

  @override
  String get reimportCookiesItemSub => 'Girişi bir tarayıcıdan alır';

  @override
  String get clearCookies => 'Giriş bilgisini sil';

  @override
  String get downloadLocationBody => 'Klasörü açmak için dokunun';

  @override
  String get aboutAppName => 'TikTok İndirici';

  @override
  String get engine => 'Motor';

  @override
  String engineSub(String version) {
    return 'yt-dlp $version. Kendiliğinden güncellenir; hemen bakmak için dokunun.';
  }

  @override
  String get engineUpToDate => 'Motor zaten güncel.';

  @override
  String get engineUpdatedTitle => 'Motor güncellendi';

  @override
  String engineUpdatedBody(String version) {
    return 'yt-dlp $version indirildi. Kullanılması için uygulama yeniden başlatılmalı.';
  }

  @override
  String get restart => 'Yeniden Başlat';

  @override
  String get restartBusy =>
      'İndirme sürüyor. Yeni motor, indirme bitip uygulama yeniden başlatılınca kullanılacak.';

  @override
  String get clearCookiesDialogTitle => 'Giriş bilgisi silinsin mi?';

  @override
  String get clearCookiesDialogBody =>
      'Giriş bilgisi bu uygulamadan silinir ve başlangıç ekranına dönersiniz. Herkese açık içerikler yine indirilebilir. İndirdiğiniz dosyalar etkilenmez.';

  @override
  String get clear => 'Sil';

  @override
  String clearCookiesFailed(String error) {
    return 'Giriş bilgisi silinemedi: $error';
  }

  @override
  String get language => 'Dil';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get statusSaved => 'Kaydedildi';

  @override
  String get statusSkipped => 'Zaten vardı';

  @override
  String get statusFailed => 'Başarısız';

  @override
  String get statusCancelled => 'İptal edildi';

  @override
  String get statusDownloading => 'İndiriliyor';

  @override
  String get statusWaitingNetwork => 'İnternet bekleniyor';

  @override
  String get statusPaused => 'Duraklatıldı';

  @override
  String get statusQueued => 'Sıraya alındı';

  @override
  String get statusDone => 'Tamamlandı';

  @override
  String get paste => 'Yapıştır';

  @override
  String get clipboardHasNoLink => 'Panoda bağlantı yok.';

  @override
  String get videosSaved => 'video kaydedildi';

  @override
  String countSkipped(int count) {
    return '$count zaten vardı';
  }

  @override
  String countFailed(int count) {
    return '$count başarısız';
  }

  @override
  String get openDownloads => 'İndirilenleri aç';

  @override
  String get openDownloadsYourself =>
      'Dosyalar uygulamasında Download/TikTok Downloader klasörüne bakın.';

  @override
  String get fileNotFound =>
      'Dosya bulunamadı. Silinmiş ya da başka bir klasöre taşınmış olabilir.';

  @override
  String get storageNeeded =>
      'Videoları kaydetmek için depolama izni gerekiyor.';

  @override
  String get notDownloadedTitle => 'İndirilemedi';

  @override
  String get howItWorks => 'Nasıl kullanılır?';

  @override
  String get howItWorksSub => 'Kısa alıştırmayı yeniden açar';

  @override
  String get skip => 'Atla';

  @override
  String get next => 'Devam';

  @override
  String get close => 'Kapat';

  @override
  String get tourShareTitle => 'Paylaş\'a dokunun';

  @override
  String get tourShareBody =>
      'Beğendiğiniz videoda Paylaş\'a, sonra TikTok Downloader\'a dokunun. Burada deneyebilirsiniz.';

  @override
  String get tourShareDoneTitle => 'Bağlantı geldi';

  @override
  String get tourShareDoneBody =>
      'Kopyalayıp yapıştırmanız gerekmez. Bir profilin ya da koleksiyonun bağlantısı, içindeki bütün videoları getirir. Başka sitelerin videoları da aynı yolla iner.';

  @override
  String get tourShareButton => 'Paylaş';

  @override
  String get tourPickTitle => 'İstediklerinizi seçin';

  @override
  String get tourPickBody =>
      'Kapaklara dokunarak seçin ya da çıkarın, sonra Başlat\'a dokunun.';

  @override
  String get tourRunTitle => 'Kapaklar renkleniyor';

  @override
  String get tourRunBody =>
      'Renk yükseldikçe video iniyor. Gerçek indirmede ekranı kapatabilir, başka uygulamaya geçebilirsiniz.';

  @override
  String get tourDoneTitle => 'Hepsi bu kadar';

  @override
  String get tourDoneBody =>
      'Dosyalar Download/TikTok Downloader klasörüne kaydedilir. Kaydedilen bir kapağa dokunursanız video açılır.';

  @override
  String get loginTitle => 'Giriş yapmanız gerekiyor mu?';

  @override
  String get loginNotNeeded => 'Girişsiz';

  @override
  String get loginNotNeededBody =>
      'Herkese açık videolar, fotoğraf gönderileri ve profiller';

  @override
  String get loginNeeded => 'Girişle';

  @override
  String get loginNeededBody =>
      'Bunlara ek olarak koleksiyonlar ve yalnızca sizin hesabınızın görebildiği içerikler';

  @override
  String get sectionFeel => 'Ses ve titreşim';

  @override
  String get sounds => 'Sesler';

  @override
  String get soundsSub =>
      'Uygulamada ve indirme bitince. Telefon sessizdeyken çalmaz.';

  @override
  String get haptics => 'Titreşim';

  @override
  String get hapticsSub => 'Seçerken, başlarken ve bitince';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Telefon gibi';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get licenses => 'Açık kaynak lisansları';

  @override
  String get noVideosFoundBodyOther => 'Bu bağlantıda video bulunamadı.';

  @override
  String get pasteLinkFirst => 'Önce bir video bağlantısı yapıştırın.';

  @override
  String get notALink => 'Bu metinde bağlantı yok.';

  @override
  String get fetchUpdating => 'Motor güncelleniyor, sonra yeniden denenecek…';

  @override
  String get clearList => 'Temizle';

  @override
  String clearListFailed(String error) {
    return 'Liste temizlenemedi: $error';
  }

  @override
  String get errorExtractionFailedOther =>
      'Site okunamadı. Biraz sonra yeniden deneyin; motor kendiliğinden güncellenir.';

  @override
  String get errorRejectedOther =>
      'Site isteği reddetti. Biraz bekleyip tekrar deneyin. Bazı siteler uygulamaların indirmesine izin vermiyor.';

  @override
  String get errorLoginRequiredOther =>
      'Bu içerik özel ya da site giriş istiyor. Bu uygulamada yalnızca TikTok hesabıyla giriş yapılabiliyor.';

  @override
  String get errorLive =>
      'Canlı yayınlar indirilemez. Yayın bitince kaydını deneyin.';

  @override
  String get errorDrm =>
      'Bu site videolarını kopya korumasıyla yayınlıyor, indirilemez.';

  @override
  String get qualityTitle => 'Video kalitesi';

  @override
  String get qualityBestShort => 'En yüksek';

  @override
  String get qualityBest => 'En yüksek kalite';

  @override
  String qualityBestIs(String quality) {
    return 'En yüksek kalite ($quality)';
  }

  @override
  String qualityAtMost(String quality) {
    return 'En fazla $quality';
  }
}
