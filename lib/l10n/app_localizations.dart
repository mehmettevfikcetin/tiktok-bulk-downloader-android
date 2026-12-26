import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TikTok Downloader'**
  String get appTitle;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is ready'**
  String updateReady(String version);

  /// No description provided for @updateReadySub.
  ///
  /// In en, this message translates to:
  /// **'Your login and your list are kept.'**
  String get updateReadySub;

  /// No description provided for @updateReadySubSize.
  ///
  /// In en, this message translates to:
  /// **'{size} MB. Your login and your list are kept.'**
  String updateReadySubSize(int size);

  /// No description provided for @updateAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAction;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading version {version}: {percent}%'**
  String updateDownloading(String version, int percent);

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing version {version}'**
  String updateInstalling(String version);

  /// No description provided for @updateInstallingSub.
  ///
  /// In en, this message translates to:
  /// **'The app closes in a moment. Tap the notification or the app icon to go on where you were.'**
  String get updateInstallingSub;

  /// No description provided for @updateFailedDownload.
  ///
  /// In en, this message translates to:
  /// **'The new version could not be downloaded. Check your internet connection; the download goes on where it stopped.'**
  String get updateFailedDownload;

  /// No description provided for @updateFailedSpace.
  ///
  /// In en, this message translates to:
  /// **'There is no room for the new version on the phone. Free some space and try again.'**
  String get updateFailedSpace;

  /// No description provided for @updateFailedInstall.
  ///
  /// In en, this message translates to:
  /// **'The installation could not be opened. You can download the new version from its page and install it; do not uninstall the app.'**
  String get updateFailedInstall;

  /// No description provided for @updatePage.
  ///
  /// In en, this message translates to:
  /// **'Version page'**
  String get updatePage;

  /// No description provided for @updatePermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission, just once'**
  String get updatePermissionTitle;

  /// No description provided for @updatePermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Android asks you to let the app update itself. Turn on \"Allow from this source\" on the next page, then come back.'**
  String get updatePermissionBody;

  /// No description provided for @updateNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed. The app cannot update itself without the permission.'**
  String get updateNotAllowed;

  /// No description provided for @appVersionSub.
  ///
  /// In en, this message translates to:
  /// **'Version {version}. Tap to look for a newer one.'**
  String appVersionSub(String version);

  /// No description provided for @appUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You are using the newest version.'**
  String get appUpToDate;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not look for a new version. Check your internet connection.'**
  String get updateCheckFailed;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in to TikTok'**
  String get logIn;

  /// No description provided for @logInShort.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logInShort;

  /// No description provided for @logInSub.
  ///
  /// In en, this message translates to:
  /// **'On TikTok\'s own page; your password is not stored'**
  String get logInSub;

  /// No description provided for @loggedIn.
  ///
  /// In en, this message translates to:
  /// **'Logged in.'**
  String get loggedIn;

  /// No description provided for @goOnWithoutLogin.
  ///
  /// In en, this message translates to:
  /// **'Go on without a login'**
  String get goOnWithoutLogin;

  /// No description provided for @loginLater.
  ///
  /// In en, this message translates to:
  /// **'You can log in later from the settings.'**
  String get loginLater;

  /// No description provided for @loginWithFile.
  ///
  /// In en, this message translates to:
  /// **'Other way: import a cookies.txt file'**
  String get loginWithFile;

  /// No description provided for @onboardingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Install Firefox for Android'**
  String get onboardingStep1Title;

  /// No description provided for @onboardingStep1Body.
  ///
  /// In en, this message translates to:
  /// **'You need Firefox because Chrome on Android does not support extensions.'**
  String get onboardingStep1Body;

  /// No description provided for @openPlayStore.
  ///
  /// In en, this message translates to:
  /// **'Open Play Store'**
  String get openPlayStore;

  /// No description provided for @onboardingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Install the cookies.txt extension'**
  String get onboardingStep2Title;

  /// No description provided for @onboardingStep2Body.
  ///
  /// In en, this message translates to:
  /// **'To manually add the extension to Firefox:\n1. Tap the three-dot menu (⋮) in Firefox\n2. Tap \'Add-ons\'\n3. Scroll to the bottom, tap \'Find more add-ons\'\n4. Search for \'cookies.txt\'\n5. Tap the extension, then tap \'Add to Firefox\'\n6. Accept the permissions'**
  String get onboardingStep2Body;

  /// No description provided for @openAddonPage.
  ///
  /// In en, this message translates to:
  /// **'Open Add-on Page in Firefox'**
  String get openAddonPage;

  /// No description provided for @onboardingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Export your cookies'**
  String get onboardingStep3Title;

  /// No description provided for @onboardingStep3Body.
  ///
  /// In en, this message translates to:
  /// **'To export your cookies:\n1. Log into TikTok in Firefox\n2. Tap the three-dot menu (⋮), then tap \'Add-ons\'\n3. Tap \'cookies.txt\' from the list\n4. In the screen that appears, tap \'Download\' next to \'Current Site\'\n5. If the download does not start: open your recent apps screen, then tap Firefox again — the download panel will appear automatically\n6. Save the downloaded .txt file — you will import it in the next step'**
  String get onboardingStep3Body;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importing;

  /// No description provided for @importCookieFile.
  ///
  /// In en, this message translates to:
  /// **'Import Cookie File'**
  String get importCookieFile;

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpenUrl(String url);

  /// No description provided for @noFileSelected.
  ///
  /// In en, this message translates to:
  /// **'No file selected.'**
  String get noFileSelected;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(String error);

  /// No description provided for @cookiesOkNoAge.
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get cookiesOkNoAge;

  /// No description provided for @cookiesOkWithAge.
  ///
  /// In en, this message translates to:
  /// **'Logged in ({days}d)'**
  String cookiesOkWithAge(int days);

  /// No description provided for @cookiesAgingNoAge.
  ///
  /// In en, this message translates to:
  /// **'The login is getting old'**
  String get cookiesAgingNoAge;

  /// No description provided for @cookiesAgingWithAge.
  ///
  /// In en, this message translates to:
  /// **'The login is getting old ({days}d)'**
  String cookiesAgingWithAge(int days);

  /// No description provided for @cookiesExpiredNoAge.
  ///
  /// In en, this message translates to:
  /// **'The login is old — log in again if something fails'**
  String get cookiesExpiredNoAge;

  /// No description provided for @cookiesExpiredWithAge.
  ///
  /// In en, this message translates to:
  /// **'The login is old ({days}d) — log in again if something fails'**
  String cookiesExpiredWithAge(int days);

  /// No description provided for @noCookiesImported.
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get noCookiesImported;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications denied. Downloads will still run, but progress will not be shown in the notification shade.'**
  String get notificationsDenied;

  /// No description provided for @failedToStartDownloads.
  ///
  /// In en, this message translates to:
  /// **'Failed to start downloads: {error}'**
  String failedToStartDownloads(String error);

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancel failed: {error}'**
  String cancelFailed(String error);

  /// No description provided for @reimportCookieTitle.
  ///
  /// In en, this message translates to:
  /// **'Import cookies.txt'**
  String get reimportCookieTitle;

  /// No description provided for @reimportCookieSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Takes the login from a browser instead'**
  String get reimportCookieSubtitle;

  /// No description provided for @openSettingsAction.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettingsAction;

  /// No description provided for @cookiesImported.
  ///
  /// In en, this message translates to:
  /// **'Cookies imported.'**
  String get cookiesImported;

  /// No description provided for @reimportFailed.
  ///
  /// In en, this message translates to:
  /// **'Re-import failed: {error}'**
  String reimportFailed(String error);

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @singleVideoNotice.
  ///
  /// In en, this message translates to:
  /// **'This link leads to a single post. To download many at once, use the link of a collection or profile.'**
  String get singleVideoNotice;

  /// No description provided for @noVideosFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'No videos found'**
  String get noVideosFoundTitle;

  /// No description provided for @noVideosFoundBody.
  ///
  /// In en, this message translates to:
  /// **'No videos were found behind this link. If the list is private or a collection, you may have to log in to TikTok.'**
  String get noVideosFoundBody;

  /// No description provided for @noVideosYetTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a video link'**
  String get noVideosYetTitle;

  /// No description provided for @noVideosYetBody.
  ///
  /// In en, this message translates to:
  /// **'In TikTok, tap Share and choose TikTok Downloader, or paste a link. Profiles and collections work too, and so do other sites such as YouTube and Instagram.'**
  String get noVideosYetBody;

  /// No description provided for @urlInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get urlInputLabel;

  /// No description provided for @urlInputHint.
  ///
  /// In en, this message translates to:
  /// **'https://www.tiktok.com/@user/collection/…'**
  String get urlInputHint;

  /// No description provided for @fetchLinks.
  ///
  /// In en, this message translates to:
  /// **'Fetch Links'**
  String get fetchLinks;

  /// No description provided for @fetchConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get fetchConnecting;

  /// No description provided for @fetchFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} video found…} other{{count} videos found…}}'**
  String fetchFound(int count);

  /// No description provided for @sharedLinkWaits.
  ///
  /// In en, this message translates to:
  /// **'Link received. Tap Fetch Links once the current list is finished or cancelled.'**
  String get sharedLinkWaits;

  /// No description provided for @videosFetched.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, one{{total} video fetched} other{{total} videos fetched}}'**
  String videosFetched(int total);

  /// No description provided for @doneOverTotal.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total}'**
  String doneOverTotal(int completed, int total);

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Start ({total})'**
  String startButton(int total);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @stopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get stopping;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retryAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Retry failed ({count})'**
  String retryAllFailed(int count);

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{selected}/{total} selected'**
  String selectedOfTotal(int selected, int total);

  /// No description provided for @errorCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Error copied to clipboard'**
  String get errorCopiedToClipboard;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resume;

  /// No description provided for @queueStopped.
  ///
  /// In en, this message translates to:
  /// **'Downloading stopped; the remaining videos were not tried. {reason}'**
  String queueStopped(String reason);

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @viewFullError.
  ///
  /// In en, this message translates to:
  /// **'View full error'**
  String get viewFullError;

  /// No description provided for @errorScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorScreenTitle;

  /// No description provided for @unknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknownError;

  /// No description provided for @errorBadCookies.
  ///
  /// In en, this message translates to:
  /// **'The login could not be read. Log in again.'**
  String get errorBadCookies;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the internet. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorLoginRequired.
  ///
  /// In en, this message translates to:
  /// **'This content is private or needs a login. Log in with an account that has access.'**
  String get errorLoginRequired;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Content not found. It may have been deleted, or the link is wrong.'**
  String get errorNotFound;

  /// No description provided for @errorRegionBlocked.
  ///
  /// In en, this message translates to:
  /// **'The site does not provide this content. It may be deleted, or blocked for your region or network.'**
  String get errorRegionBlocked;

  /// No description provided for @errorRejected.
  ///
  /// In en, this message translates to:
  /// **'TikTok refused the request. Wait a little and try again; if it keeps happening, log in again.'**
  String get errorRejected;

  /// No description provided for @errorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This link is not supported. Try the link of the video\'s own page.'**
  String get errorUnsupported;

  /// No description provided for @errorExtractionFailed.
  ///
  /// In en, this message translates to:
  /// **'The TikTok page could not be read. Log in again, or try again later; the engine updates itself.'**
  String get errorExtractionFailed;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The video was downloaded but could not be saved to the device. Check your free space.'**
  String get errorSaveFailed;

  /// No description provided for @errorUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The engine could not be updated. Check your internet connection and try again.'**
  String get errorUpdateFailed;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error: {detail}'**
  String errorUnexpected(String detail);

  /// No description provided for @sectionCookies.
  ///
  /// In en, this message translates to:
  /// **'TikTok login'**
  String get sectionCookies;

  /// No description provided for @sectionDownloadLocation.
  ///
  /// In en, this message translates to:
  /// **'Download location'**
  String get sectionDownloadLocation;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get sectionAbout;

  /// No description provided for @sectionAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// No description provided for @reimportCookiesItem.
  ///
  /// In en, this message translates to:
  /// **'Import cookies.txt'**
  String get reimportCookiesItem;

  /// No description provided for @reimportCookiesItemSub.
  ///
  /// In en, this message translates to:
  /// **'Takes the login from a browser instead'**
  String get reimportCookiesItemSub;

  /// No description provided for @clearCookies.
  ///
  /// In en, this message translates to:
  /// **'Delete login'**
  String get clearCookies;

  /// No description provided for @downloadLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open the folder'**
  String get downloadLocationBody;

  /// No description provided for @aboutAppName.
  ///
  /// In en, this message translates to:
  /// **'TikTok Downloader'**
  String get aboutAppName;

  /// No description provided for @engine.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get engine;

  /// No description provided for @engineSub.
  ///
  /// In en, this message translates to:
  /// **'yt-dlp {version}. Updates itself; tap to look now.'**
  String engineSub(String version);

  /// No description provided for @engineUpToDate.
  ///
  /// In en, this message translates to:
  /// **'The engine is already up to date.'**
  String get engineUpToDate;

  /// No description provided for @engineUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Engine updated'**
  String get engineUpdatedTitle;

  /// No description provided for @engineUpdatedBody.
  ///
  /// In en, this message translates to:
  /// **'yt-dlp {version} was downloaded. The app must restart to use it.'**
  String engineUpdatedBody(String version);

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @restartBusy.
  ///
  /// In en, this message translates to:
  /// **'Downloads are running. The new engine will be used once they finish and the app is restarted.'**
  String get restartBusy;

  /// No description provided for @clearCookiesDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the login?'**
  String get clearCookiesDialogTitle;

  /// No description provided for @clearCookiesDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The login is deleted from this app and you return to the start screen. Public content can still be downloaded. Your downloaded files are not affected.'**
  String get clearCookiesDialogBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get clear;

  /// No description provided for @clearCookiesFailed.
  ///
  /// In en, this message translates to:
  /// **'The login could not be deleted: {error}'**
  String clearCookiesFailed(String error);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @statusSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get statusSaved;

  /// No description provided for @statusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Already saved'**
  String get statusSkipped;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get statusDownloading;

  /// No description provided for @statusWaitingNetwork.
  ///
  /// In en, this message translates to:
  /// **'Waiting for internet'**
  String get statusWaitingNetwork;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @clipboardHasNoLink.
  ///
  /// In en, this message translates to:
  /// **'There is no link on the clipboard.'**
  String get clipboardHasNoLink;

  /// No description provided for @videosSaved.
  ///
  /// In en, this message translates to:
  /// **'videos saved'**
  String get videosSaved;

  /// No description provided for @countSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} already saved'**
  String countSkipped(int count);

  /// No description provided for @countFailed.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String countFailed(int count);

  /// No description provided for @openDownloads.
  ///
  /// In en, this message translates to:
  /// **'Open downloads'**
  String get openDownloads;

  /// No description provided for @openDownloadsYourself.
  ///
  /// In en, this message translates to:
  /// **'Look in the folder Download/TikTok Downloader of your files app.'**
  String get openDownloadsYourself;

  /// No description provided for @fileNotFound.
  ///
  /// In en, this message translates to:
  /// **'The file was not found. It may have been deleted or moved to another folder.'**
  String get fileNotFound;

  /// No description provided for @storageNeeded.
  ///
  /// In en, this message translates to:
  /// **'Saving videos needs the storage permission.'**
  String get storageNeeded;

  /// No description provided for @notDownloadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get notDownloadedTitle;

  /// No description provided for @howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How does it work?'**
  String get howItWorks;

  /// No description provided for @howItWorksSub.
  ///
  /// In en, this message translates to:
  /// **'Opens the short exercise again'**
  String get howItWorksSub;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get next;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @tourShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap Share'**
  String get tourShareTitle;

  /// No description provided for @tourShareBody.
  ///
  /// In en, this message translates to:
  /// **'On a video you like, tap Share and then TikTok Downloader. You can try it here.'**
  String get tourShareBody;

  /// No description provided for @tourShareDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'The link is here'**
  String get tourShareDoneTitle;

  /// No description provided for @tourShareDoneBody.
  ///
  /// In en, this message translates to:
  /// **'There is no need to copy and paste. The link of a profile or collection brings all of its videos. Videos of other sites download the same way.'**
  String get tourShareDoneBody;

  /// No description provided for @tourShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get tourShareButton;

  /// No description provided for @tourPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what you want'**
  String get tourPickTitle;

  /// No description provided for @tourPickBody.
  ///
  /// In en, this message translates to:
  /// **'Tap covers to choose them or leave them out, then tap Start.'**
  String get tourPickBody;

  /// No description provided for @tourRunTitle.
  ///
  /// In en, this message translates to:
  /// **'The covers get their colour'**
  String get tourRunTitle;

  /// No description provided for @tourRunBody.
  ///
  /// In en, this message translates to:
  /// **'As the colour rises, the video comes in. In a real download you can turn the screen off or use another app.'**
  String get tourRunBody;

  /// No description provided for @tourDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'That is all'**
  String get tourDoneTitle;

  /// No description provided for @tourDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The files are saved in the folder Download/TikTok Downloader. Tap a saved cover to open its video.'**
  String get tourDoneBody;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Do you need to log in?'**
  String get loginTitle;

  /// No description provided for @loginNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Without a login'**
  String get loginNotNeeded;

  /// No description provided for @loginNotNeededBody.
  ///
  /// In en, this message translates to:
  /// **'Public videos, photo posts and profiles'**
  String get loginNotNeededBody;

  /// No description provided for @loginNeeded.
  ///
  /// In en, this message translates to:
  /// **'With a login'**
  String get loginNeeded;

  /// No description provided for @loginNeededBody.
  ///
  /// In en, this message translates to:
  /// **'Collections as well, and everything that only your account can see'**
  String get loginNeededBody;

  /// No description provided for @sectionFeel.
  ///
  /// In en, this message translates to:
  /// **'Sound and vibration'**
  String get sectionFeel;

  /// No description provided for @sounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get sounds;

  /// No description provided for @soundsSub.
  ///
  /// In en, this message translates to:
  /// **'In the app and when a download is finished. Silent when your phone is.'**
  String get soundsSub;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get haptics;

  /// No description provided for @hapticsSub.
  ///
  /// In en, this message translates to:
  /// **'When choosing, starting and finishing'**
  String get hapticsSub;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Like the phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get licenses;

  /// No description provided for @noVideosFoundBodyOther.
  ///
  /// In en, this message translates to:
  /// **'No videos were found behind this link.'**
  String get noVideosFoundBodyOther;

  /// No description provided for @pasteLinkFirst.
  ///
  /// In en, this message translates to:
  /// **'Paste a video link first.'**
  String get pasteLinkFirst;

  /// No description provided for @notALink.
  ///
  /// In en, this message translates to:
  /// **'There is no link in this text.'**
  String get notALink;

  /// No description provided for @fetchUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating the engine, then trying again…'**
  String get fetchUpdating;

  /// No description provided for @clearList.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearList;

  /// No description provided for @clearListFailed.
  ///
  /// In en, this message translates to:
  /// **'The list could not be cleared: {error}'**
  String clearListFailed(String error);

  /// No description provided for @errorExtractionFailedOther.
  ///
  /// In en, this message translates to:
  /// **'The site could not be read. Try again later; the engine updates itself.'**
  String get errorExtractionFailedOther;

  /// No description provided for @errorRejectedOther.
  ///
  /// In en, this message translates to:
  /// **'The site refused the request. Wait a little and try again. Some sites do not let apps download.'**
  String get errorRejectedOther;

  /// No description provided for @errorLoginRequiredOther.
  ///
  /// In en, this message translates to:
  /// **'This content is private, or the site asks for a login. In this app you can only log in to TikTok.'**
  String get errorLoginRequiredOther;

  /// No description provided for @errorLive.
  ///
  /// In en, this message translates to:
  /// **'Live streams cannot be downloaded. Try the recording once it is over.'**
  String get errorLive;

  /// No description provided for @errorDrm.
  ///
  /// In en, this message translates to:
  /// **'This site protects its videos against copying, so they cannot be downloaded.'**
  String get errorDrm;

  /// No description provided for @qualityTitle.
  ///
  /// In en, this message translates to:
  /// **'Video quality'**
  String get qualityTitle;

  /// No description provided for @qualityBestShort.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get qualityBestShort;

  /// No description provided for @qualityBest.
  ///
  /// In en, this message translates to:
  /// **'Best quality'**
  String get qualityBest;

  /// No description provided for @qualityBestIs.
  ///
  /// In en, this message translates to:
  /// **'Best quality ({quality})'**
  String qualityBestIs(String quality);

  /// No description provided for @qualityAtMost.
  ///
  /// In en, this message translates to:
  /// **'{quality} at most'**
  String qualityAtMost(String quality);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
