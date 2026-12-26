// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TikTok Downloader';

  @override
  String updateReady(String version) {
    return 'Version $version is ready';
  }

  @override
  String get updateReadySub => 'Your login and your list are kept.';

  @override
  String updateReadySubSize(int size) {
    return '$size MB. Your login and your list are kept.';
  }

  @override
  String get updateAction => 'Update';

  @override
  String updateDownloading(String version, int percent) {
    return 'Downloading version $version: $percent%';
  }

  @override
  String updateInstalling(String version) {
    return 'Installing version $version';
  }

  @override
  String get updateInstallingSub =>
      'The app closes in a moment. Tap the notification or the app icon to go on where you were.';

  @override
  String get updateFailedDownload =>
      'The new version could not be downloaded. Check your internet connection; the download goes on where it stopped.';

  @override
  String get updateFailedSpace =>
      'There is no room for the new version on the phone. Free some space and try again.';

  @override
  String get updateFailedInstall =>
      'The installation could not be opened. You can download the new version from its page and install it; do not uninstall the app.';

  @override
  String get updatePage => 'Version page';

  @override
  String get updatePermissionTitle => 'Permission, just once';

  @override
  String get updatePermissionBody =>
      'Android asks you to let the app update itself. Turn on \"Allow from this source\" on the next page, then come back.';

  @override
  String get updateNotAllowed =>
      'Not allowed. The app cannot update itself without the permission.';

  @override
  String appVersionSub(String version) {
    return 'Version $version. Tap to look for a newer one.';
  }

  @override
  String get appUpToDate => 'You are using the newest version.';

  @override
  String get updateCheckFailed =>
      'Could not look for a new version. Check your internet connection.';

  @override
  String get later => 'Later';

  @override
  String get logIn => 'Log in to TikTok';

  @override
  String get logInShort => 'Log in';

  @override
  String get logInSub => 'On TikTok\'s own page; your password is not stored';

  @override
  String get loggedIn => 'Logged in.';

  @override
  String get goOnWithoutLogin => 'Go on without a login';

  @override
  String get loginLater => 'You can log in later from the settings.';

  @override
  String get loginWithFile => 'Other way: import a cookies.txt file';

  @override
  String get onboardingStep1Title => 'Install Firefox for Android';

  @override
  String get onboardingStep1Body =>
      'You need Firefox because Chrome on Android does not support extensions.';

  @override
  String get openPlayStore => 'Open Play Store';

  @override
  String get onboardingStep2Title => 'Install the cookies.txt extension';

  @override
  String get onboardingStep2Body =>
      'To manually add the extension to Firefox:\n1. Tap the three-dot menu (⋮) in Firefox\n2. Tap \'Add-ons\'\n3. Scroll to the bottom, tap \'Find more add-ons\'\n4. Search for \'cookies.txt\'\n5. Tap the extension, then tap \'Add to Firefox\'\n6. Accept the permissions';

  @override
  String get openAddonPage => 'Open Add-on Page in Firefox';

  @override
  String get onboardingStep3Title => 'Export your cookies';

  @override
  String get onboardingStep3Body =>
      'To export your cookies:\n1. Log into TikTok in Firefox\n2. Tap the three-dot menu (⋮), then tap \'Add-ons\'\n3. Tap \'cookies.txt\' from the list\n4. In the screen that appears, tap \'Download\' next to \'Current Site\'\n5. If the download does not start: open your recent apps screen, then tap Firefox again — the download panel will appear automatically\n6. Save the downloaded .txt file — you will import it in the next step';

  @override
  String get importing => 'Importing…';

  @override
  String get importCookieFile => 'Import Cookie File';

  @override
  String couldNotOpenUrl(String url) {
    return 'Could not open $url';
  }

  @override
  String get noFileSelected => 'No file selected.';

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get cookiesOkNoAge => 'Logged in';

  @override
  String cookiesOkWithAge(int days) {
    return 'Logged in (${days}d)';
  }

  @override
  String get cookiesAgingNoAge => 'The login is getting old';

  @override
  String cookiesAgingWithAge(int days) {
    return 'The login is getting old (${days}d)';
  }

  @override
  String get cookiesExpiredNoAge =>
      'The login is old — log in again if something fails';

  @override
  String cookiesExpiredWithAge(int days) {
    return 'The login is old (${days}d) — log in again if something fails';
  }

  @override
  String get noCookiesImported => 'Not logged in';

  @override
  String get notificationsDenied =>
      'Notifications denied. Downloads will still run, but progress will not be shown in the notification shade.';

  @override
  String failedToStartDownloads(String error) {
    return 'Failed to start downloads: $error';
  }

  @override
  String cancelFailed(String error) {
    return 'Cancel failed: $error';
  }

  @override
  String get reimportCookieTitle => 'Import cookies.txt';

  @override
  String get reimportCookieSubtitle => 'Takes the login from a browser instead';

  @override
  String get openSettingsAction => 'Open Settings';

  @override
  String get cookiesImported => 'Cookies imported.';

  @override
  String reimportFailed(String error) {
    return 'Re-import failed: $error';
  }

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get singleVideoNotice =>
      'This link leads to a single post. To download many at once, use the link of a collection or profile.';

  @override
  String get noVideosFoundTitle => 'No videos found';

  @override
  String get noVideosFoundBody =>
      'No videos were found behind this link. If the list is private or a collection, you may have to log in to TikTok.';

  @override
  String get noVideosYetTitle => 'Start with a video link';

  @override
  String get noVideosYetBody =>
      'In TikTok, tap Share and choose TikTok Downloader, or paste a link. Profiles and collections work too, and so do other sites such as YouTube and Instagram.';

  @override
  String get urlInputLabel => 'Video link';

  @override
  String get urlInputHint => 'https://www.tiktok.com/@user/collection/…';

  @override
  String get fetchLinks => 'Fetch Links';

  @override
  String get fetchConnecting => 'Connecting…';

  @override
  String fetchFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count videos found…',
      one: '$count video found…',
    );
    return '$_temp0';
  }

  @override
  String get sharedLinkWaits =>
      'Link received. Tap Fetch Links once the current list is finished or cancelled.';

  @override
  String videosFetched(int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total videos fetched',
      one: '$total video fetched',
    );
    return '$_temp0';
  }

  @override
  String doneOverTotal(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String startButton(int total) {
    return 'Start ($total)';
  }

  @override
  String get pause => 'Pause';

  @override
  String get stopping => 'Stopping…';

  @override
  String get cancel => 'Cancel';

  @override
  String retryAllFailed(int count) {
    return 'Retry failed ($count)';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected/$total selected';
  }

  @override
  String get errorCopiedToClipboard => 'Error copied to clipboard';

  @override
  String get retry => 'Retry';

  @override
  String get resume => 'Continue';

  @override
  String queueStopped(String reason) {
    return 'Downloading stopped; the remaining videos were not tried. $reason';
  }

  @override
  String get copy => 'Copy';

  @override
  String get viewFullError => 'View full error';

  @override
  String get errorScreenTitle => 'Error';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get errorBadCookies => 'The login could not be read. Log in again.';

  @override
  String get errorNetwork =>
      'Could not connect to the internet. Check your connection and try again.';

  @override
  String get errorLoginRequired =>
      'This content is private or needs a login. Log in with an account that has access.';

  @override
  String get errorNotFound =>
      'Content not found. It may have been deleted, or the link is wrong.';

  @override
  String get errorRegionBlocked =>
      'The site does not provide this content. It may be deleted, or blocked for your region or network.';

  @override
  String get errorRejected =>
      'TikTok refused the request. Wait a little and try again; if it keeps happening, log in again.';

  @override
  String get errorUnsupported =>
      'This link is not supported. Try the link of the video\'s own page.';

  @override
  String get errorExtractionFailed =>
      'The TikTok page could not be read. Log in again, or try again later; the engine updates itself.';

  @override
  String get errorSaveFailed =>
      'The video was downloaded but could not be saved to the device. Check your free space.';

  @override
  String get errorUpdateFailed =>
      'The engine could not be updated. Check your internet connection and try again.';

  @override
  String errorUnexpected(String detail) {
    return 'Unexpected error: $detail';
  }

  @override
  String get sectionCookies => 'TikTok login';

  @override
  String get sectionDownloadLocation => 'Download location';

  @override
  String get sectionAbout => 'About';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get reimportCookiesItem => 'Import cookies.txt';

  @override
  String get reimportCookiesItemSub => 'Takes the login from a browser instead';

  @override
  String get clearCookies => 'Delete login';

  @override
  String get downloadLocationBody => 'Tap to open the folder';

  @override
  String get aboutAppName => 'TikTok Downloader';

  @override
  String get engine => 'Engine';

  @override
  String engineSub(String version) {
    return 'yt-dlp $version. Updates itself; tap to look now.';
  }

  @override
  String get engineUpToDate => 'The engine is already up to date.';

  @override
  String get engineUpdatedTitle => 'Engine updated';

  @override
  String engineUpdatedBody(String version) {
    return 'yt-dlp $version was downloaded. The app must restart to use it.';
  }

  @override
  String get restart => 'Restart';

  @override
  String get restartBusy =>
      'Downloads are running. The new engine will be used once they finish and the app is restarted.';

  @override
  String get clearCookiesDialogTitle => 'Delete the login?';

  @override
  String get clearCookiesDialogBody =>
      'The login is deleted from this app and you return to the start screen. Public content can still be downloaded. Your downloaded files are not affected.';

  @override
  String get clear => 'Delete';

  @override
  String clearCookiesFailed(String error) {
    return 'The login could not be deleted: $error';
  }

  @override
  String get language => 'Language';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get statusSaved => 'Saved';

  @override
  String get statusSkipped => 'Already saved';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusDownloading => 'Downloading';

  @override
  String get statusWaitingNetwork => 'Waiting for internet';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusDone => 'Done';

  @override
  String get paste => 'Paste';

  @override
  String get clipboardHasNoLink => 'There is no link on the clipboard.';

  @override
  String get videosSaved => 'videos saved';

  @override
  String countSkipped(int count) {
    return '$count already saved';
  }

  @override
  String countFailed(int count) {
    return '$count failed';
  }

  @override
  String get openDownloads => 'Open downloads';

  @override
  String get openDownloadsYourself =>
      'Look in the folder Download/TikTok Downloader of your files app.';

  @override
  String get fileNotFound =>
      'The file was not found. It may have been deleted or moved to another folder.';

  @override
  String get storageNeeded => 'Saving videos needs the storage permission.';

  @override
  String get notDownloadedTitle => 'Not downloaded';

  @override
  String get howItWorks => 'How does it work?';

  @override
  String get howItWorksSub => 'Opens the short exercise again';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Continue';

  @override
  String get close => 'Close';

  @override
  String get tourShareTitle => 'Tap Share';

  @override
  String get tourShareBody =>
      'On a video you like, tap Share and then TikTok Downloader. You can try it here.';

  @override
  String get tourShareDoneTitle => 'The link is here';

  @override
  String get tourShareDoneBody =>
      'There is no need to copy and paste. The link of a profile or collection brings all of its videos. Videos of other sites download the same way.';

  @override
  String get tourShareButton => 'Share';

  @override
  String get tourPickTitle => 'Choose what you want';

  @override
  String get tourPickBody =>
      'Tap covers to choose them or leave them out, then tap Start.';

  @override
  String get tourRunTitle => 'The covers get their colour';

  @override
  String get tourRunBody =>
      'As the colour rises, the video comes in. In a real download you can turn the screen off or use another app.';

  @override
  String get tourDoneTitle => 'That is all';

  @override
  String get tourDoneBody =>
      'The files are saved in the folder Download/TikTok Downloader. Tap a saved cover to open its video.';

  @override
  String get loginTitle => 'Do you need to log in?';

  @override
  String get loginNotNeeded => 'Without a login';

  @override
  String get loginNotNeededBody => 'Public videos, photo posts and profiles';

  @override
  String get loginNeeded => 'With a login';

  @override
  String get loginNeededBody =>
      'Collections as well, and everything that only your account can see';

  @override
  String get sectionFeel => 'Sound and vibration';

  @override
  String get sounds => 'Sounds';

  @override
  String get soundsSub =>
      'In the app and when a download is finished. Silent when your phone is.';

  @override
  String get haptics => 'Vibration';

  @override
  String get hapticsSub => 'When choosing, starting and finishing';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'Like the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get licenses => 'Open source licences';

  @override
  String get noVideosFoundBodyOther => 'No videos were found behind this link.';

  @override
  String get pasteLinkFirst => 'Paste a video link first.';

  @override
  String get notALink => 'There is no link in this text.';

  @override
  String get fetchUpdating => 'Updating the engine, then trying again…';

  @override
  String get clearList => 'Clear';

  @override
  String clearListFailed(String error) {
    return 'The list could not be cleared: $error';
  }

  @override
  String get errorExtractionFailedOther =>
      'The site could not be read. Try again later; the engine updates itself.';

  @override
  String get errorRejectedOther =>
      'The site refused the request. Wait a little and try again. Some sites do not let apps download.';

  @override
  String get errorLoginRequiredOther =>
      'This content is private, or the site asks for a login. In this app you can only log in to TikTok.';

  @override
  String get errorLive =>
      'Live streams cannot be downloaded. Try the recording once it is over.';

  @override
  String get errorDrm =>
      'This site protects its videos against copying, so they cannot be downloaded.';

  @override
  String get qualityTitle => 'Video quality';

  @override
  String get qualityBestShort => 'Best';

  @override
  String get qualityBest => 'Best quality';

  @override
  String qualityBestIs(String quality) {
    return 'Best quality ($quality)';
  }

  @override
  String qualityAtMost(String quality) {
    return '$quality at most';
  }
}
