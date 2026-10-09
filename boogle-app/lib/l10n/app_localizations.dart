import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[];

  /// No description provided for @appTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA'**
  String get appTitle;

  /// No description provided for @mmReconnectBanner.
  ///
  /// In en_GB, this message translates to:
  /// **'You have a game in progress'**
  String get mmReconnectBanner;

  /// No description provided for @mmReconnectAction.
  ///
  /// In en_GB, this message translates to:
  /// **'Reconnect'**
  String get mmReconnectAction;

  /// No description provided for @mmQuotaLeft.
  ///
  /// In en_GB, this message translates to:
  /// **'{remaining} of {limit} games left today'**
  String get mmQuotaLeft;

  /// No description provided for @mmQuotaUnlimited.
  ///
  /// In en_GB, this message translates to:
  /// **'Unlimited 1v1 games'**
  String get mmQuotaUnlimited;

  /// No description provided for @mmQuotaPremiumHook.
  ///
  /// In en_GB, this message translates to:
  /// **'Go Premium: unlimited 1v1'**
  String get mmQuotaPremiumHook;

  /// No description provided for @resultsEloPending.
  ///
  /// In en_GB, this message translates to:
  /// **'No connection: your ELO will be saved when you reconnect.'**
  String get resultsEloPending;

  /// No description provided for @achGames1.
  ///
  /// In en_GB, this message translates to:
  /// **'First game'**
  String get achGames1;

  /// No description provided for @achGames10.
  ///
  /// In en_GB, this message translates to:
  /// **'10 games'**
  String get achGames10;

  /// No description provided for @achGames25.
  ///
  /// In en_GB, this message translates to:
  /// **'25 games'**
  String get achGames25;

  /// No description provided for @achGames50.
  ///
  /// In en_GB, this message translates to:
  /// **'50 games'**
  String get achGames50;

  /// No description provided for @achGames100.
  ///
  /// In en_GB, this message translates to:
  /// **'100 games'**
  String get achGames100;

  /// No description provided for @achGames250.
  ///
  /// In en_GB, this message translates to:
  /// **'250 games'**
  String get achGames250;

  /// No description provided for @achGames500.
  ///
  /// In en_GB, this message translates to:
  /// **'500 games'**
  String get achGames500;

  /// No description provided for @achGames1000.
  ///
  /// In en_GB, this message translates to:
  /// **'1000 games'**
  String get achGames1000;

  /// No description provided for @achGames2500.
  ///
  /// In en_GB, this message translates to:
  /// **'2500 games'**
  String get achGames2500;

  /// No description provided for @achBestStreak5.
  ///
  /// In en_GB, this message translates to:
  /// **'5-day streak'**
  String get achBestStreak5;

  /// No description provided for @achBestStreak15.
  ///
  /// In en_GB, this message translates to:
  /// **'15-day streak'**
  String get achBestStreak15;

  /// No description provided for @achBestStreak30.
  ///
  /// In en_GB, this message translates to:
  /// **'30-day streak'**
  String get achBestStreak30;

  /// No description provided for @achBestStreak60.
  ///
  /// In en_GB, this message translates to:
  /// **'60-day streak'**
  String get achBestStreak60;

  /// No description provided for @achBestStreak180.
  ///
  /// In en_GB, this message translates to:
  /// **'180-day streak'**
  String get achBestStreak180;

  /// No description provided for @achLongWord9.
  ///
  /// In en_GB, this message translates to:
  /// **'9-letter word'**
  String get achLongWord9;

  /// No description provided for @achLongWords109.
  ///
  /// In en_GB, this message translates to:
  /// **'10 9-letter words'**
  String get achLongWords109;

  /// No description provided for @achLongWords259.
  ///
  /// In en_GB, this message translates to:
  /// **'25 9-letter words'**
  String get achLongWords259;

  /// No description provided for @achLongWords509.
  ///
  /// In en_GB, this message translates to:
  /// **'50 9-letter words'**
  String get achLongWords509;

  /// No description provided for @achDailyTotal500.
  ///
  /// In en_GB, this message translates to:
  /// **'500 challenges'**
  String get achDailyTotal500;

  /// No description provided for @achDailyTotal1000.
  ///
  /// In en_GB, this message translates to:
  /// **'1000 challenges'**
  String get achDailyTotal1000;

  /// No description provided for @achDailyStreak180.
  ///
  /// In en_GB, this message translates to:
  /// **'180-day streak'**
  String get achDailyStreak180;

  /// No description provided for @achMpGames50.
  ///
  /// In en_GB, this message translates to:
  /// **'50 online games'**
  String get achMpGames50;

  /// No description provided for @achMpWins1000.
  ///
  /// In en_GB, this message translates to:
  /// **'1000 online wins'**
  String get achMpWins1000;

  /// No description provided for @achDuelPlayed10.
  ///
  /// In en_GB, this message translates to:
  /// **'10 duels'**
  String get achDuelPlayed10;

  /// No description provided for @achDuelPlayed25.
  ///
  /// In en_GB, this message translates to:
  /// **'25 duels'**
  String get achDuelPlayed25;

  /// No description provided for @achDuelWins50.
  ///
  /// In en_GB, this message translates to:
  /// **'50 duel wins'**
  String get achDuelWins50;

  /// No description provided for @achDuelStreak5.
  ///
  /// In en_GB, this message translates to:
  /// **'5 duel win streak'**
  String get achDuelStreak5;

  /// No description provided for @achBotWins50.
  ///
  /// In en_GB, this message translates to:
  /// **'50 bot wins'**
  String get achBotWins50;

  /// No description provided for @achBotWins100.
  ///
  /// In en_GB, this message translates to:
  /// **'100 bot wins'**
  String get achBotWins100;

  /// No description provided for @achBotDefeat10.
  ///
  /// In en_GB, this message translates to:
  /// **'10 bots defeated'**
  String get achBotDefeat10;

  /// No description provided for @achBotStars40.
  ///
  /// In en_GB, this message translates to:
  /// **'40 stars'**
  String get achBotStars40;

  /// No description provided for @achGames1Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play your first game'**
  String get achGames1Desc;

  /// No description provided for @achGames10Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 10 games in total'**
  String get achGames10Desc;

  /// No description provided for @achGames25Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 25 games in total'**
  String get achGames25Desc;

  /// No description provided for @achGames50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 50 games in total'**
  String get achGames50Desc;

  /// No description provided for @achGames100Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 100 games in total'**
  String get achGames100Desc;

  /// No description provided for @achGames250Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 250 games in total'**
  String get achGames250Desc;

  /// No description provided for @achGames500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 500 games in total'**
  String get achGames500Desc;

  /// No description provided for @achGames1000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 1000 games in total'**
  String get achGames1000Desc;

  /// No description provided for @achGames2500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 2500 games in total'**
  String get achGames2500Desc;

  /// No description provided for @achBestStreak5Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Reach a 5-day streak in the daily challenge'**
  String get achBestStreak5Desc;

  /// No description provided for @achBestStreak15Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Reach a 15-day streak in the daily challenge'**
  String get achBestStreak15Desc;

  /// No description provided for @achBestStreak30Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Reach a 30-day streak in the daily challenge'**
  String get achBestStreak30Desc;

  /// No description provided for @achBestStreak60Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Reach a 60-day streak in the daily challenge'**
  String get achBestStreak60Desc;

  /// No description provided for @achBestStreak180Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Reach a 180-day streak in the daily challenge'**
  String get achBestStreak180Desc;

  /// No description provided for @achLongWord9Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find a 9+ letter word'**
  String get achLongWord9Desc;

  /// No description provided for @achLongWords109Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 10 words of 9+ letters'**
  String get achLongWords109Desc;

  /// No description provided for @achLongWords259Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 25 words of 9+ letters'**
  String get achLongWords259Desc;

  /// No description provided for @achLongWords509Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 50 words of 9+ letters'**
  String get achLongWords509Desc;

  /// No description provided for @achDailyTotal500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 500 daily challenges'**
  String get achDailyTotal500Desc;

  /// No description provided for @achDailyTotal1000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 1000 daily challenges'**
  String get achDailyTotal1000Desc;

  /// No description provided for @achDailyStreak180Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Reach a 180-day streak in the daily challenge'**
  String get achDailyStreak180Desc;

  /// No description provided for @achMpGames50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 50 multiplayer games'**
  String get achMpGames50Desc;

  /// No description provided for @achMpWins1000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 1000 multiplayer games'**
  String get achMpWins1000Desc;

  /// No description provided for @achDuelPlayed10Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 10 duels'**
  String get achDuelPlayed10Desc;

  /// No description provided for @achDuelPlayed25Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play 25 duels'**
  String get achDuelPlayed25Desc;

  /// No description provided for @achDuelWins50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 50 duels'**
  String get achDuelWins50Desc;

  /// No description provided for @achDuelStreak5Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 5 duels in a row'**
  String get achDuelStreak5Desc;

  /// No description provided for @achBotWins50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 50 games against bots'**
  String get achBotWins50Desc;

  /// No description provided for @achBotWins100Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 100 games against bots'**
  String get achBotWins100Desc;

  /// No description provided for @achBotDefeat10Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Defeat 10 different bots'**
  String get achBotDefeat10Desc;

  /// No description provided for @achBotStars40Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Earn 40 stars against bots'**
  String get achBotStars40Desc;

  /// No description provided for @appSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Improve your vocabulary whilst playing'**
  String get appSubtitle;

  /// No description provided for @findWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Find the words'**
  String get findWords;

  /// No description provided for @loading.
  ///
  /// In en_GB, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @loadingDictionaries.
  ///
  /// In en_GB, this message translates to:
  /// **'Loading dictionaries...'**
  String get loadingDictionaries;

  /// No description provided for @preparingEverything.
  ///
  /// In en_GB, this message translates to:
  /// **'Preparing everything for you...'**
  String get preparingEverything;

  /// No description provided for @ready.
  ///
  /// In en_GB, this message translates to:
  /// **'Ready!'**
  String get ready;

  /// No description provided for @privacyMatters.
  ///
  /// In en_GB, this message translates to:
  /// **'Your privacy matters'**
  String get privacyMatters;

  /// No description provided for @privacyDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA respects your privacy. We only collect minimal data necessary for the game to function.'**
  String get privacyDescription;

  /// No description provided for @dataOnDevice.
  ///
  /// In en_GB, this message translates to:
  /// **'Data on your device'**
  String get dataOnDevice;

  /// No description provided for @dataOnDeviceDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Your statistics, achievements, and preferences are stored only on your phone.'**
  String get dataOnDeviceDesc;

  /// No description provided for @multiplayerMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer mode'**
  String get multiplayerMode;

  /// No description provided for @multiplayerModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We only store match data temporarily (deleted after 24h).'**
  String get multiplayerModeDesc;

  /// No description provided for @noAds.
  ///
  /// In en_GB, this message translates to:
  /// **'No adverts'**
  String get noAds;

  /// No description provided for @noAdsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We don\'t share, sell, or use your data for advertising.'**
  String get noAdsDesc;

  /// No description provided for @customizeExperience.
  ///
  /// In en_GB, this message translates to:
  /// **'Customise your experience:'**
  String get customizeExperience;

  /// No description provided for @usageStats.
  ///
  /// In en_GB, this message translates to:
  /// **'Usage statistics'**
  String get usageStats;

  /// No description provided for @usageStatsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Help us improve the app (completely anonymous)'**
  String get usageStatsDesc;

  /// No description provided for @newsNotifications.
  ///
  /// In en_GB, this message translates to:
  /// **'News notifications'**
  String get newsNotifications;

  /// No description provided for @newsNotificationsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Receive alerts about new features'**
  String get newsNotificationsDesc;

  /// No description provided for @byContinuing.
  ///
  /// In en_GB, this message translates to:
  /// **'By continuing, you accept our '**
  String get byContinuing;

  /// No description provided for @privacyPolicy.
  ///
  /// In en_GB, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @and.
  ///
  /// In en_GB, this message translates to:
  /// **' and our '**
  String get and;

  /// No description provided for @termsConditions.
  ///
  /// In en_GB, this message translates to:
  /// **'Terms and Conditions'**
  String get termsConditions;

  /// No description provided for @reject.
  ///
  /// In en_GB, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @acceptContinue.
  ///
  /// In en_GB, this message translates to:
  /// **'Accept and continue'**
  String get acceptContinue;

  /// No description provided for @consentRequired.
  ///
  /// In en_GB, this message translates to:
  /// **'Consent required'**
  String get consentRequired;

  /// No description provided for @consentRequiredDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'To use LETRIXA we need you to accept our Privacy Policy and Terms of Use.'**
  String get consentRequiredDesc;

  /// No description provided for @essentialDataOnly.
  ///
  /// In en_GB, this message translates to:
  /// **'We only store essential data on your device for the game to work.'**
  String get essentialDataOnly;

  /// No description provided for @exit.
  ///
  /// In en_GB, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @reviewAgain.
  ///
  /// In en_GB, this message translates to:
  /// **'Review again'**
  String get reviewAgain;

  /// No description provided for @whatsYourName.
  ///
  /// In en_GB, this message translates to:
  /// **'What\'s your name?'**
  String get whatsYourName;

  /// No description provided for @yourName.
  ///
  /// In en_GB, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @chooseAvatar.
  ///
  /// In en_GB, this message translates to:
  /// **'Choose your avatar'**
  String get chooseAvatar;

  /// No description provided for @selectLanguage.
  ///
  /// In en_GB, this message translates to:
  /// **'Select your language'**
  String get selectLanguage;

  /// No description provided for @continueButton.
  ///
  /// In en_GB, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @enterNamePlease.
  ///
  /// In en_GB, this message translates to:
  /// **'Please enter your name'**
  String get enterNamePlease;

  /// No description provided for @nameTooShort.
  ///
  /// In en_GB, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameTooShort;

  /// No description provided for @createRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Create Room'**
  String get createRoom;

  /// No description provided for @joinRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Join Room'**
  String get joinRoom;

  /// No description provided for @enterCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter code'**
  String get enterCode;

  /// No description provided for @askCodeFromHost.
  ///
  /// In en_GB, this message translates to:
  /// **'Ask for the code from the room creator'**
  String get askCodeFromHost;

  /// No description provided for @join.
  ///
  /// In en_GB, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @or.
  ///
  /// In en_GB, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @scanQR.
  ///
  /// In en_GB, this message translates to:
  /// **'Scan QR code'**
  String get scanQR;

  /// No description provided for @codesExpire.
  ///
  /// In en_GB, this message translates to:
  /// **'Codes expire after 24 hours of inactivity'**
  String get codesExpire;

  /// No description provided for @dailyChallenge.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallenge;

  /// No description provided for @challenge.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge'**
  String get challenge;

  /// No description provided for @challengeCompleted.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge completed'**
  String get challengeCompleted;

  /// No description provided for @congratulations.
  ///
  /// In en_GB, this message translates to:
  /// **'Congratulations!'**
  String get congratulations;

  /// No description provided for @gameOver.
  ///
  /// In en_GB, this message translates to:
  /// **'Game Over'**
  String get gameOver;

  /// No description provided for @correctIn.
  ///
  /// In en_GB, this message translates to:
  /// **'Correct in'**
  String get correctIn;

  /// No description provided for @attempt.
  ///
  /// In en_GB, this message translates to:
  /// **'attempt'**
  String get attempt;

  /// No description provided for @attempts.
  ///
  /// In en_GB, this message translates to:
  /// **'attempts'**
  String get attempts;

  /// No description provided for @notCorrect.
  ///
  /// In en_GB, this message translates to:
  /// **'Incorrect (5/5 attempts)'**
  String get notCorrect;

  /// No description provided for @completedIn.
  ///
  /// In en_GB, this message translates to:
  /// **'Completed in'**
  String get completedIn;

  /// No description provided for @comeTomorrow.
  ///
  /// In en_GB, this message translates to:
  /// **'Come back tomorrow for a new challenge!'**
  String get comeTomorrow;

  /// No description provided for @tryOtherLanguage.
  ///
  /// In en_GB, this message translates to:
  /// **'💡 Change language to try another challenge today'**
  String get tryOtherLanguage;

  /// No description provided for @find7Letters.
  ///
  /// In en_GB, this message translates to:
  /// **'Find the 7-letter word'**
  String get find7Letters;

  /// No description provided for @tapLetters.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap letters to form a 7-letter word'**
  String get tapLetters;

  /// No description provided for @must7Letters.
  ///
  /// In en_GB, this message translates to:
  /// **'You must form a 7-letter word'**
  String get must7Letters;

  /// No description provided for @wordWas.
  ///
  /// In en_GB, this message translates to:
  /// **'The word was'**
  String get wordWas;

  /// No description provided for @didntFind.
  ///
  /// In en_GB, this message translates to:
  /// **'You didn\'t find the word in 5 attempts.'**
  String get didntFind;

  /// No description provided for @keepTrying.
  ///
  /// In en_GB, this message translates to:
  /// **'Keep trying tomorrow!'**
  String get keepTrying;

  /// No description provided for @submit.
  ///
  /// In en_GB, this message translates to:
  /// **'SUBMIT'**
  String get submit;

  /// No description provided for @close.
  ///
  /// In en_GB, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @share.
  ///
  /// In en_GB, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @canYouDoBetter.
  ///
  /// In en_GB, this message translates to:
  /// **'Can you do better? Download LETRIXA!'**
  String get canYouDoBetter;

  /// No description provided for @errorSharing.
  ///
  /// In en_GB, this message translates to:
  /// **'Error sharing'**
  String get errorSharing;

  /// No description provided for @profile.
  ///
  /// In en_GB, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @wordsFound.
  ///
  /// In en_GB, this message translates to:
  /// **'words found'**
  String get wordsFound;

  /// No description provided for @changeLanguage.
  ///
  /// In en_GB, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @chooseYourLanguage.
  ///
  /// In en_GB, this message translates to:
  /// **'Choose your language'**
  String get chooseYourLanguage;

  /// No description provided for @searchLanguagePlaceholder.
  ///
  /// In en_GB, this message translates to:
  /// **'Search language...'**
  String get searchLanguagePlaceholder;

  /// No description provided for @languageMultiRegion.
  ///
  /// In en_GB, this message translates to:
  /// **'several regions'**
  String get languageMultiRegion;

  /// No description provided for @requestLanguageCta.
  ///
  /// In en_GB, this message translates to:
  /// **'Missing your language? Request it'**
  String get requestLanguageCta;

  /// No description provided for @requestLanguageTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Which language is missing?'**
  String get requestLanguageTitle;

  /// No description provided for @requestLanguageHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Type the language you want'**
  String get requestLanguageHint;

  /// No description provided for @requestLanguageSent.
  ///
  /// In en_GB, this message translates to:
  /// **'Thanks! We\'ll consider your request'**
  String get requestLanguageSent;

  /// No description provided for @sendRequest.
  ///
  /// In en_GB, this message translates to:
  /// **'Send'**
  String get sendRequest;

  /// No description provided for @selectPreferredLanguage.
  ///
  /// In en_GB, this message translates to:
  /// **'Select your preferred language'**
  String get selectPreferredLanguage;

  /// No description provided for @generalStats.
  ///
  /// In en_GB, this message translates to:
  /// **'General Statistics'**
  String get generalStats;

  /// No description provided for @seasonBadgesTab.
  ///
  /// In en_GB, this message translates to:
  /// **'Badges'**
  String get seasonBadgesTab;

  /// No description provided for @seasonBadgesIntro.
  ///
  /// In en_GB, this message translates to:
  /// **'Each season lasts 3 months. When it ends, the top players of each language earn a badge.'**
  String get seasonBadgesIntro;

  /// No description provided for @seasonBadgesEmpty.
  ///
  /// In en_GB, this message translates to:
  /// **'You have no badges yet. Climb the season ranking to earn one!'**
  String get seasonBadgesEmpty;

  /// No description provided for @seasonBadgesRank.
  ///
  /// In en_GB, this message translates to:
  /// **'Rank'**
  String get seasonBadgesRank;

  /// No description provided for @profileTotalGames.
  ///
  /// In en_GB, this message translates to:
  /// **'Total games'**
  String get profileTotalGames;

  /// No description provided for @profileLongestWord.
  ///
  /// In en_GB, this message translates to:
  /// **'Longest word'**
  String get profileLongestWord;

  /// No description provided for @profileMultiplayerTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer'**
  String get profileMultiplayerTitle;

  /// No description provided for @profileMultiplayerSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Real-time matches'**
  String get profileMultiplayerSubtitle;

  /// No description provided for @profileMultiplayerEmpty.
  ///
  /// In en_GB, this message translates to:
  /// **'Play your first multiplayer match'**
  String get profileMultiplayerEmpty;

  /// No description provided for @profileMpPlayed.
  ///
  /// In en_GB, this message translates to:
  /// **'Played'**
  String get profileMpPlayed;

  /// No description provided for @profileMpWins.
  ///
  /// In en_GB, this message translates to:
  /// **'Wins'**
  String get profileMpWins;

  /// No description provided for @profileMpWinRate.
  ///
  /// In en_GB, this message translates to:
  /// **'Win rate'**
  String get profileMpWinRate;

  /// No description provided for @profileMpWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Words'**
  String get profileMpWords;

  /// No description provided for @profileMpPoints.
  ///
  /// In en_GB, this message translates to:
  /// **'Points'**
  String get profileMpPoints;

  /// No description provided for @wins.
  ///
  /// In en_GB, this message translates to:
  /// **'Wins'**
  String get wins;

  /// No description provided for @words.
  ///
  /// In en_GB, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @wordsByLength.
  ///
  /// In en_GB, this message translates to:
  /// **'Words by Length'**
  String get wordsByLength;

  /// No description provided for @topWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Top 10 Words'**
  String get topWords;

  /// No description provided for @botStatsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Bot Mode'**
  String get botStatsTitle;

  /// No description provided for @topBotsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Most played bots'**
  String get topBotsTitle;

  /// No description provided for @reset.
  ///
  /// In en_GB, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @resetTopWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Reset list'**
  String get resetTopWords;

  /// No description provided for @resetTopWordsConfirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Are you sure you want to clear your most-found words list? This cannot be undone.'**
  String get resetTopWordsConfirm;

  /// No description provided for @noWords.
  ///
  /// In en_GB, this message translates to:
  /// **'You haven\'t found any words yet'**
  String get noWords;

  /// No description provided for @games.
  ///
  /// In en_GB, this message translates to:
  /// **'Games'**
  String get games;

  /// No description provided for @attemptsDistribution.
  ///
  /// In en_GB, this message translates to:
  /// **'Attempts distribution'**
  String get attemptsDistribution;

  /// No description provided for @editProfile.
  ///
  /// In en_GB, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @name.
  ///
  /// In en_GB, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @cancel.
  ///
  /// In en_GB, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en_GB, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @practiceResults.
  ///
  /// In en_GB, this message translates to:
  /// **'Practice Results'**
  String get practiceResults;

  /// No description provided for @timeUp.
  ///
  /// In en_GB, this message translates to:
  /// **'🎉 Time\'s up! 🎉'**
  String get timeUp;

  /// No description provided for @points.
  ///
  /// In en_GB, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @board.
  ///
  /// In en_GB, this message translates to:
  /// **'Board'**
  String get board;

  /// No description provided for @yourFoundWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Your Found Words'**
  String get yourFoundWords;

  /// No description provided for @noWordsFound.
  ///
  /// In en_GB, this message translates to:
  /// **'You didn\'t find any words'**
  String get noWordsFound;

  /// No description provided for @possibleWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Possible Words on Board'**
  String get possibleWords;

  /// No description provided for @hideWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Hide words'**
  String get hideWords;

  /// No description provided for @showAllWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Show all words'**
  String get showAllWords;

  /// No description provided for @home.
  ///
  /// In en_GB, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @playAgain.
  ///
  /// In en_GB, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// No description provided for @letters.
  ///
  /// In en_GB, this message translates to:
  /// **'letters'**
  String get letters;

  /// No description provided for @chooseBoardSize.
  ///
  /// In en_GB, this message translates to:
  /// **'Choose board size'**
  String get chooseBoardSize;

  /// No description provided for @numberOfRounds.
  ///
  /// In en_GB, this message translates to:
  /// **'Number of rounds'**
  String get numberOfRounds;

  /// No description provided for @oneMinute.
  ///
  /// In en_GB, this message translates to:
  /// **'1 minute'**
  String get oneMinute;

  /// No description provided for @oneHalfMinutes.
  ///
  /// In en_GB, this message translates to:
  /// **'1.5 minutes'**
  String get oneHalfMinutes;

  /// No description provided for @twoMinutes.
  ///
  /// In en_GB, this message translates to:
  /// **'2 minutes'**
  String get twoMinutes;

  /// No description provided for @roomExpires24h.
  ///
  /// In en_GB, this message translates to:
  /// **'Room expires in 24h if unused'**
  String get roomExpires24h;

  /// No description provided for @roomCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Room Code'**
  String get roomCode;

  /// No description provided for @shareThisCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Share this code'**
  String get shareThisCode;

  /// No description provided for @copyCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @playersInRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Players in room'**
  String get playersInRoom;

  /// No description provided for @shareCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Share code'**
  String get shareCode;

  /// No description provided for @goToWaitingRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Go to Waiting Room'**
  String get goToWaitingRoom;

  /// No description provided for @waitingForPlayers.
  ///
  /// In en_GB, this message translates to:
  /// **'Waiting for players...'**
  String get waitingForPlayers;

  /// No description provided for @codeCopied.
  ///
  /// In en_GB, this message translates to:
  /// **'Code copied to clipboard'**
  String get codeCopied;

  /// No description provided for @joinMyGame.
  ///
  /// In en_GB, this message translates to:
  /// **'Join my LETRIXA game! 🎮\n\nCode: {code}\n\n👉 Tap the link to join instantly:\n{link}\n\nIf you don\'t have LETRIXA yet, the link will take you to download it.'**
  String get joinMyGame;

  /// No description provided for @letrixaInvitation.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA Invitation'**
  String get letrixaInvitation;

  /// No description provided for @cancelRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Cancel Room'**
  String get cancelRoom;

  /// No description provided for @cancelRoomWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'There are other players in the room. If you cancel, they will be disconnected.'**
  String get cancelRoomWarning;

  /// No description provided for @stayInRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Stay'**
  String get stayInRoom;

  /// No description provided for @cancelRoomConfirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Cancel Room'**
  String get cancelRoomConfirm;

  /// No description provided for @roomCancelled.
  ///
  /// In en_GB, this message translates to:
  /// **'Room cancelled'**
  String get roomCancelled;

  /// No description provided for @errorCancellingRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Error cancelling room'**
  String get errorCancellingRoom;

  /// No description provided for @howToPlay.
  ///
  /// In en_GB, this message translates to:
  /// **'How to Play'**
  String get howToPlay;

  /// No description provided for @gameRules.
  ///
  /// In en_GB, this message translates to:
  /// **'Game Rules'**
  String get gameRules;

  /// No description provided for @objective.
  ///
  /// In en_GB, this message translates to:
  /// **'Objective'**
  String get objective;

  /// No description provided for @objectiveDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'Form words by connecting adjacent letters on the board. The longer the word, the more points you get!'**
  String get objectiveDescription;

  /// No description provided for @howToSelect.
  ///
  /// In en_GB, this message translates to:
  /// **'How to Select'**
  String get howToSelect;

  /// No description provided for @howToSelectDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap or drag through adjacent letters (horizontal, vertical, or diagonal). You can\'t use the same letter twice in a word.'**
  String get howToSelectDescription;

  /// No description provided for @wordRules.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Rules'**
  String get wordRules;

  /// No description provided for @wordRulesDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'• Minimum 3 letters\n• Must be a valid dictionary word\n• Letters must be adjacent\n• Can\'t repeat the same letter in a word'**
  String get wordRulesDescription;

  /// No description provided for @scoring.
  ///
  /// In en_GB, this message translates to:
  /// **'Scoring'**
  String get scoring;

  /// No description provided for @scoringDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'• 3 letters: 1 point\n• 4 letters: 2 points\n• 5 letters: 3 points\n• 6 letters: 5 points\n• 7+ letters: 8 points'**
  String get scoringDescription;

  /// No description provided for @tips.
  ///
  /// In en_GB, this message translates to:
  /// **'Tips'**
  String get tips;

  /// No description provided for @tipsDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'• Look for common prefixes and suffixes\n• Try starting with vowels\n• Don\'t forget diagonal connections\n• Longer words give more points'**
  String get tipsDescription;

  /// No description provided for @gotIt.
  ///
  /// In en_GB, this message translates to:
  /// **'Got it!'**
  String get gotIt;

  /// No description provided for @hello.
  ///
  /// In en_GB, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @player.
  ///
  /// In en_GB, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @selectGameMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Select a game mode'**
  String get selectGameMode;

  /// No description provided for @practiceMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Practice Mode'**
  String get practiceMode;

  /// No description provided for @practiceModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play solo and improve your skills'**
  String get practiceModeDesc;

  /// No description provided for @multiplayerButton.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer'**
  String get multiplayerButton;

  /// No description provided for @multiplayerDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Compete with other players'**
  String get multiplayerDesc;

  /// No description provided for @dailyChallengeButton.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallengeButton;

  /// No description provided for @dailyChallengeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'New challenge every day'**
  String get dailyChallengeDesc;

  /// No description provided for @motivationalPhrase.
  ///
  /// In en_GB, this message translates to:
  /// **'Exercise your mind whilst playing'**
  String get motivationalPhrase;

  /// No description provided for @tutorialSkip.
  ///
  /// In en_GB, this message translates to:
  /// **'Skip'**
  String get tutorialSkip;

  /// No description provided for @tutorialNext.
  ///
  /// In en_GB, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// No description provided for @tutorialStart.
  ///
  /// In en_GB, this message translates to:
  /// **'Start!'**
  String get tutorialStart;

  /// No description provided for @tutorialStep1Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Welcome to LETRIXA!'**
  String get tutorialStep1Title;

  /// No description provided for @tutorialStep1Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find words by connecting adjacent letters on the board. The more words you find, the more points you earn!'**
  String get tutorialStep1Desc;

  /// No description provided for @tutorialStep2Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Select letters'**
  String get tutorialStep2Title;

  /// No description provided for @tutorialStep2Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap or drag your finger over letters to form words. Letters must be next to each other (horizontal, vertical, or diagonal).'**
  String get tutorialStep2Desc;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Validate your words'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep3Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Valid words light up in green. Invalid ones in red. Remember that words must be at least 3 letters!'**
  String get tutorialStep3Desc;

  /// No description provided for @tutorialStep4Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Game modes'**
  String get tutorialStep4Title;

  /// No description provided for @tutorialStep4Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Compete 1v1 in real time, play in rooms with friends, practise solo, or try the Daily Challenge: a 7-letter word every day!'**
  String get tutorialStep4Desc;

  /// No description provided for @tutorialRealtimeTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Real-time 1v1'**
  String get tutorialRealtimeTitle;

  /// No description provided for @tutorialRealtimeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We instantly match you with an opponent at your level for a live game. Every match raises or lowers your ELO.'**
  String get tutorialRealtimeDesc;

  /// No description provided for @tutorialFriendsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Friends'**
  String get tutorialFriendsTitle;

  /// No description provided for @tutorialFriendsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Add friends, see their ELO and challenge them anytime. Compete with people you know.'**
  String get tutorialFriendsDesc;

  /// No description provided for @tutorialValidCorrect.
  ///
  /// In en_GB, this message translates to:
  /// **'Correct'**
  String get tutorialValidCorrect;

  /// No description provided for @tutorialValidRepeated.
  ///
  /// In en_GB, this message translates to:
  /// **'Repeated'**
  String get tutorialValidRepeated;

  /// No description provided for @tutorialValidInvalid.
  ///
  /// In en_GB, this message translates to:
  /// **'Invalid'**
  String get tutorialValidInvalid;

  /// No description provided for @tutorialModeMultiplayer.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer'**
  String get tutorialModeMultiplayer;

  /// No description provided for @tutorialModeIndividual.
  ///
  /// In en_GB, this message translates to:
  /// **'Solo Play'**
  String get tutorialModeIndividual;

  /// No description provided for @tutorialModeDailyChallenge.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get tutorialModeDailyChallenge;

  /// No description provided for @tutorialModeDuel.
  ///
  /// In en_GB, this message translates to:
  /// **'1v1 Duel'**
  String get tutorialModeDuel;

  /// No description provided for @tutorialModeBot.
  ///
  /// In en_GB, this message translates to:
  /// **'Vs BOTs'**
  String get tutorialModeBot;

  /// No description provided for @tutorialDuelTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Duel Mode'**
  String get tutorialDuelTitle;

  /// No description provided for @tutorialDuelDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge a friend to a turn-based 1v1 duel: share a link or code, play the same board, and the higher score wins. Earn season points!'**
  String get tutorialDuelDesc;

  /// No description provided for @tutorialBotTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Play vs BOTs'**
  String get tutorialBotTitle;

  /// No description provided for @tutorialBotDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Take on 17 bots, each with its own personality, from easy to expert. Beat them to earn up to 3 stars per bot and unlock achievements. Some are Premium-only.'**
  String get tutorialBotDesc;

  /// No description provided for @tutorialScoringTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'How does scoring work?'**
  String get tutorialScoringTitle;

  /// No description provided for @tutorialScoringDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Longer words score more. Bonus points for winning and being fast!'**
  String get tutorialScoringDesc;

  /// No description provided for @tutorialRankingsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Rankings & ELO'**
  String get tutorialRankingsTitle;

  /// No description provided for @tutorialRankingsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Every match raises or lowers your ELO. Compete on the global and per-language rankings, in time-limited seasons.'**
  String get tutorialRankingsDesc;

  /// No description provided for @tutorialLeaguesTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Private Leagues'**
  String get tutorialLeaguesTitle;

  /// No description provided for @tutorialLeaguesDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Create a league with a code and compete with friends in your own ranking for a limited time. Show who rules the words!'**
  String get tutorialLeaguesDesc;

  /// No description provided for @tutorialPremiumTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Go Premium'**
  String get tutorialPremiumTitle;

  /// No description provided for @tutorialPremiumDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'One-time purchase, no subscription: unlock the exclusive bots, create private leagues and keep your progress backed up in the cloud. Support the game.'**
  String get tutorialPremiumDesc;

  /// No description provided for @bottomHome.
  ///
  /// In en_GB, this message translates to:
  /// **'Home'**
  String get bottomHome;

  /// No description provided for @bottomAchievements.
  ///
  /// In en_GB, this message translates to:
  /// **'Achievements'**
  String get bottomAchievements;

  /// No description provided for @bottomProfile.
  ///
  /// In en_GB, this message translates to:
  /// **'Profile'**
  String get bottomProfile;

  /// No description provided for @bottomSettings.
  ///
  /// In en_GB, this message translates to:
  /// **'Settings'**
  String get bottomSettings;

  /// No description provided for @settings.
  ///
  /// In en_GB, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @sounds.
  ///
  /// In en_GB, this message translates to:
  /// **'Sounds'**
  String get sounds;

  /// No description provided for @masterVolume.
  ///
  /// In en_GB, this message translates to:
  /// **'Master Volume'**
  String get masterVolume;

  /// No description provided for @tapSound.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap sound'**
  String get tapSound;

  /// No description provided for @successSound.
  ///
  /// In en_GB, this message translates to:
  /// **'Success sound'**
  String get successSound;

  /// No description provided for @errorSound.
  ///
  /// In en_GB, this message translates to:
  /// **'Error sound'**
  String get errorSound;

  /// No description provided for @celebrationMusic.
  ///
  /// In en_GB, this message translates to:
  /// **'Celebration music'**
  String get celebrationMusic;

  /// No description provided for @notifications.
  ///
  /// In en_GB, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @dailyReminder.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @dailyReminders.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily reminders'**
  String get dailyReminders;

  /// No description provided for @reminderTime.
  ///
  /// In en_GB, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @tapToChange.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap to change'**
  String get tapToChange;

  /// No description provided for @notificationsEnabled.
  ///
  /// In en_GB, this message translates to:
  /// **'Notifications enabled'**
  String get notificationsEnabled;

  /// No description provided for @notificationsDisabled.
  ///
  /// In en_GB, this message translates to:
  /// **'Notifications disabled'**
  String get notificationsDisabled;

  /// No description provided for @information.
  ///
  /// In en_GB, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @aboutLetrixa.
  ///
  /// In en_GB, this message translates to:
  /// **'About LETRIXA'**
  String get aboutLetrixa;

  /// No description provided for @versionLegalInfo.
  ///
  /// In en_GB, this message translates to:
  /// **'Version, legal and information'**
  String get versionLegalInfo;

  /// No description provided for @achievements.
  ///
  /// In en_GB, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @unlocked.
  ///
  /// In en_GB, this message translates to:
  /// **'Unlocked'**
  String get unlocked;

  /// No description provided for @totalProgress.
  ///
  /// In en_GB, this message translates to:
  /// **'Total Progress'**
  String get totalProgress;

  /// No description provided for @noAchievements.
  ///
  /// In en_GB, this message translates to:
  /// **'No achievements in this category'**
  String get noAchievements;

  /// No description provided for @achievementUnlocked.
  ///
  /// In en_GB, this message translates to:
  /// **'Achievement Unlocked!'**
  String get achievementUnlocked;

  /// No description provided for @categoryWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Words'**
  String get categoryWords;

  /// No description provided for @categoryGames.
  ///
  /// In en_GB, this message translates to:
  /// **'Games'**
  String get categoryGames;

  /// No description provided for @categoryStreak.
  ///
  /// In en_GB, this message translates to:
  /// **'Streaks'**
  String get categoryStreak;

  /// No description provided for @categoryDailyChallenge.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get categoryDailyChallenge;

  /// No description provided for @categorySocial.
  ///
  /// In en_GB, this message translates to:
  /// **'Social'**
  String get categorySocial;

  /// No description provided for @level.
  ///
  /// In en_GB, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @currentLevel.
  ///
  /// In en_GB, this message translates to:
  /// **'Current Level'**
  String get currentLevel;

  /// No description provided for @nextLevel.
  ///
  /// In en_GB, this message translates to:
  /// **'Next Level'**
  String get nextLevel;

  /// No description provided for @levelProgress.
  ///
  /// In en_GB, this message translates to:
  /// **'Level Progress'**
  String get levelProgress;

  /// No description provided for @maxLevelReached.
  ///
  /// In en_GB, this message translates to:
  /// **'Max Level Reached!'**
  String get maxLevelReached;

  /// No description provided for @viewLevels.
  ///
  /// In en_GB, this message translates to:
  /// **'View Levels'**
  String get viewLevels;

  /// No description provided for @levelApprentice.
  ///
  /// In en_GB, this message translates to:
  /// **'Letter Apprentice'**
  String get levelApprentice;

  /// No description provided for @levelWordHunter.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Hunter'**
  String get levelWordHunter;

  /// No description provided for @levelNoviceScribe.
  ///
  /// In en_GB, this message translates to:
  /// **'Novice Scribe'**
  String get levelNoviceScribe;

  /// No description provided for @levelEmergingPoet.
  ///
  /// In en_GB, this message translates to:
  /// **'Emerging Poet'**
  String get levelEmergingPoet;

  /// No description provided for @levelBuddingLiterate.
  ///
  /// In en_GB, this message translates to:
  /// **'Budding Literate'**
  String get levelBuddingLiterate;

  /// No description provided for @levelSkilledOrator.
  ///
  /// In en_GB, this message translates to:
  /// **'Skilled Orator'**
  String get levelSkilledOrator;

  /// No description provided for @levelVerboseMaster.
  ///
  /// In en_GB, this message translates to:
  /// **'Verbose Master'**
  String get levelVerboseMaster;

  /// No description provided for @levelLexicalScholar.
  ///
  /// In en_GB, this message translates to:
  /// **'Lexical Scholar'**
  String get levelLexicalScholar;

  /// No description provided for @levelGrammarSage.
  ///
  /// In en_GB, this message translates to:
  /// **'Grammar Sage'**
  String get levelGrammarSage;

  /// No description provided for @levelProseVirtuoso.
  ///
  /// In en_GB, this message translates to:
  /// **'Prose Virtuoso'**
  String get levelProseVirtuoso;

  /// No description provided for @levelDictionaryGuardian.
  ///
  /// In en_GB, this message translates to:
  /// **'Dictionary Guardian'**
  String get levelDictionaryGuardian;

  /// No description provided for @levelLinguisticArchitect.
  ///
  /// In en_GB, this message translates to:
  /// **'Linguistic Architect'**
  String get levelLinguisticArchitect;

  /// No description provided for @levelWordMagician.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Magician'**
  String get levelWordMagician;

  /// No description provided for @levelSyntaxEmperor.
  ///
  /// In en_GB, this message translates to:
  /// **'Syntax Emperor'**
  String get levelSyntaxEmperor;

  /// No description provided for @levelLexicalLegend.
  ///
  /// In en_GB, this message translates to:
  /// **'Lexical Legend'**
  String get levelLexicalLegend;

  /// No description provided for @achFirstWord.
  ///
  /// In en_GB, this message translates to:
  /// **'First Word!'**
  String get achFirstWord;

  /// No description provided for @achFirstWordDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find your first word'**
  String get achFirstWordDesc;

  /// No description provided for @achWordCollector10.
  ///
  /// In en_GB, this message translates to:
  /// **'Collector'**
  String get achWordCollector10;

  /// No description provided for @achWordCollector10Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 10 words'**
  String get achWordCollector10Desc;

  /// No description provided for @achWordCollector50.
  ///
  /// In en_GB, this message translates to:
  /// **'Enthusiast'**
  String get achWordCollector50;

  /// No description provided for @achWordCollector50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 50 words'**
  String get achWordCollector50Desc;

  /// No description provided for @achWordCollector100.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Expert'**
  String get achWordCollector100;

  /// No description provided for @achWordCollector100Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 100 words'**
  String get achWordCollector100Desc;

  /// No description provided for @achWordCollector250.
  ///
  /// In en_GB, this message translates to:
  /// **'Persistent Seeker'**
  String get achWordCollector250;

  /// No description provided for @achWordCollector250Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 250 words'**
  String get achWordCollector250Desc;

  /// No description provided for @achWordCollector500.
  ///
  /// In en_GB, this message translates to:
  /// **'Language Master'**
  String get achWordCollector500;

  /// No description provided for @achWordCollector500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 500 words'**
  String get achWordCollector500Desc;

  /// No description provided for @achWordCollector1000.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Collector'**
  String get achWordCollector1000;

  /// No description provided for @achWordCollector1000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 1000 words'**
  String get achWordCollector1000Desc;

  /// No description provided for @achWordCollector2500.
  ///
  /// In en_GB, this message translates to:
  /// **'Verbal Legend'**
  String get achWordCollector2500;

  /// No description provided for @achWordCollector2500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 2500 words'**
  String get achWordCollector2500Desc;

  /// No description provided for @achWordCollector5000.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Titan'**
  String get achWordCollector5000;

  /// No description provided for @achWordCollector5000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 5000 words'**
  String get achWordCollector5000Desc;

  /// No description provided for @achWordCollector7500.
  ///
  /// In en_GB, this message translates to:
  /// **'Lexical Guru'**
  String get achWordCollector7500;

  /// No description provided for @achWordCollector7500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 7500 words'**
  String get achWordCollector7500Desc;

  /// No description provided for @achWordCollector10000.
  ///
  /// In en_GB, this message translates to:
  /// **'Supreme Master'**
  String get achWordCollector10000;

  /// No description provided for @achWordCollector10000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 10000 words'**
  String get achWordCollector10000Desc;

  /// No description provided for @achWordCollector15000.
  ///
  /// In en_GB, this message translates to:
  /// **'Lexicon Emperor'**
  String get achWordCollector15000;

  /// No description provided for @achWordCollector15000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 15000 words'**
  String get achWordCollector15000Desc;

  /// No description provided for @achWordCollector25000.
  ///
  /// In en_GB, this message translates to:
  /// **'Word God'**
  String get achWordCollector25000;

  /// No description provided for @achWordCollector25000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 25000 words'**
  String get achWordCollector25000Desc;

  /// No description provided for @achWordCollector50000.
  ///
  /// In en_GB, this message translates to:
  /// **'Verbal Omniscient'**
  String get achWordCollector50000;

  /// No description provided for @achWordCollector50000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 50000 words'**
  String get achWordCollector50000Desc;

  /// No description provided for @achWordCollector100000.
  ///
  /// In en_GB, this message translates to:
  /// **'Eternal Legend'**
  String get achWordCollector100000;

  /// No description provided for @achWordCollector100000Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 100000 words'**
  String get achWordCollector100000Desc;

  /// No description provided for @achLongWord6.
  ///
  /// In en_GB, this message translates to:
  /// **'Long Word'**
  String get achLongWord6;

  /// No description provided for @achLongWord6Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find a 6+ letter word'**
  String get achLongWord6Desc;

  /// No description provided for @achLongWords10_6.
  ///
  /// In en_GB, this message translates to:
  /// **'Long Seeker'**
  String get achLongWords10_6;

  /// No description provided for @achLongWords10_6Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 10 words with 6+ letters'**
  String get achLongWords10_6Desc;

  /// No description provided for @achLongWords50_6.
  ///
  /// In en_GB, this message translates to:
  /// **'Long Expert'**
  String get achLongWords50_6;

  /// No description provided for @achLongWords50_6Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 50 words with 6+ letters'**
  String get achLongWords50_6Desc;

  /// No description provided for @achLongWords100_6.
  ///
  /// In en_GB, this message translates to:
  /// **'Long Master'**
  String get achLongWords100_6;

  /// No description provided for @achLongWords100_6Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 100 words with 6+ letters'**
  String get achLongWords100_6Desc;

  /// No description provided for @achLongWords250_6.
  ///
  /// In en_GB, this message translates to:
  /// **'Long Collector'**
  String get achLongWords250_6;

  /// No description provided for @achLongWords250_6Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 250 words with 6+ letters'**
  String get achLongWords250_6Desc;

  /// No description provided for @achLongWord7.
  ///
  /// In en_GB, this message translates to:
  /// **'Very Long Word'**
  String get achLongWord7;

  /// No description provided for @achLongWord7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find a 7+ letter word'**
  String get achLongWord7Desc;

  /// No description provided for @achLongWords10_7.
  ///
  /// In en_GB, this message translates to:
  /// **'Giant Hunter'**
  String get achLongWords10_7;

  /// No description provided for @achLongWords10_7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 10 words with 7+ letters'**
  String get achLongWords10_7Desc;

  /// No description provided for @achLongWords25_7.
  ///
  /// In en_GB, this message translates to:
  /// **'Giant Expert'**
  String get achLongWords25_7;

  /// No description provided for @achLongWords25_7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 25 words with 7+ letters'**
  String get achLongWords25_7Desc;

  /// No description provided for @achLongWords50_7.
  ///
  /// In en_GB, this message translates to:
  /// **'Giant Master'**
  String get achLongWords50_7;

  /// No description provided for @achLongWords50_7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 50 words with 7+ letters'**
  String get achLongWords50_7Desc;

  /// No description provided for @achLongWords100_7.
  ///
  /// In en_GB, this message translates to:
  /// **'Giant Collector'**
  String get achLongWords100_7;

  /// No description provided for @achLongWords100_7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 100 words with 7+ letters'**
  String get achLongWords100_7Desc;

  /// No description provided for @achLongWords250_7.
  ///
  /// In en_GB, this message translates to:
  /// **'Giant Legend'**
  String get achLongWords250_7;

  /// No description provided for @achLongWords250_7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 250 words with 7+ letters'**
  String get achLongWords250_7Desc;

  /// No description provided for @achLongWord8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Word'**
  String get achLongWord8;

  /// No description provided for @achLongWord8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find an 8+ letter word'**
  String get achLongWord8Desc;

  /// No description provided for @achLongWords5_8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Seeker'**
  String get achLongWords5_8;

  /// No description provided for @achLongWords5_8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 5 words with 8+ letters'**
  String get achLongWords5_8Desc;

  /// No description provided for @achLongWords10_8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Hunter'**
  String get achLongWords10_8;

  /// No description provided for @achLongWords10_8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 10 words with 8+ letters'**
  String get achLongWords10_8Desc;

  /// No description provided for @achLongWords25_8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Expert'**
  String get achLongWords25_8;

  /// No description provided for @achLongWords25_8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 25 words with 8+ letters'**
  String get achLongWords25_8Desc;

  /// No description provided for @achLongWords50_8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Master'**
  String get achLongWords50_8;

  /// No description provided for @achLongWords50_8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 50 words with 8+ letters'**
  String get achLongWords50_8Desc;

  /// No description provided for @achLongWords100_8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Titan'**
  String get achLongWords100_8;

  /// No description provided for @achLongWords100_8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 100 words with 8+ letters'**
  String get achLongWords100_8Desc;

  /// No description provided for @achLongWords250_8.
  ///
  /// In en_GB, this message translates to:
  /// **'Epic Legend'**
  String get achLongWords250_8;

  /// No description provided for @achLongWords250_8Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find 250 words with 8+ letters'**
  String get achLongWords250_8Desc;

  /// No description provided for @achMultiplayerFirst.
  ///
  /// In en_GB, this message translates to:
  /// **'Social'**
  String get achMultiplayerFirst;

  /// No description provided for @achMultiplayerFirstDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play your first multiplayer game'**
  String get achMultiplayerFirstDesc;

  /// No description provided for @achMultiplayerWin.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer Champion'**
  String get achMultiplayerWin;

  /// No description provided for @achMultiplayerWinDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win a multiplayer game'**
  String get achMultiplayerWinDesc;

  /// No description provided for @achMultiplayerWins5.
  ///
  /// In en_GB, this message translates to:
  /// **'Active Winner'**
  String get achMultiplayerWins5;

  /// No description provided for @achMultiplayerWins5Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 5 multiplayer games'**
  String get achMultiplayerWins5Desc;

  /// No description provided for @achMultiplayerWins10.
  ///
  /// In en_GB, this message translates to:
  /// **'MP Veteran'**
  String get achMultiplayerWins10;

  /// No description provided for @achMultiplayerWins10Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 10 multiplayer games'**
  String get achMultiplayerWins10Desc;

  /// No description provided for @achMultiplayerWins25.
  ///
  /// In en_GB, this message translates to:
  /// **'Consistent Champion'**
  String get achMultiplayerWins25;

  /// No description provided for @achMultiplayerWins25Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 25 multiplayer games'**
  String get achMultiplayerWins25Desc;

  /// No description provided for @achMultiplayerWins50.
  ///
  /// In en_GB, this message translates to:
  /// **'Dominator'**
  String get achMultiplayerWins50;

  /// No description provided for @achMultiplayerWins50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 50 multiplayer games'**
  String get achMultiplayerWins50Desc;

  /// No description provided for @achMultiplayerWins100.
  ///
  /// In en_GB, this message translates to:
  /// **'Invincible'**
  String get achMultiplayerWins100;

  /// No description provided for @achMultiplayerWins100Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 100 multiplayer games'**
  String get achMultiplayerWins100Desc;

  /// No description provided for @achMultiplayerWins250.
  ///
  /// In en_GB, this message translates to:
  /// **'MP Legend'**
  String get achMultiplayerWins250;

  /// No description provided for @achMultiplayerWins250Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 250 multiplayer games'**
  String get achMultiplayerWins250Desc;

  /// No description provided for @achMultiplayerWins500.
  ///
  /// In en_GB, this message translates to:
  /// **'PvP God'**
  String get achMultiplayerWins500;

  /// No description provided for @achMultiplayerWins500Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 500 multiplayer games'**
  String get achMultiplayerWins500Desc;

  /// No description provided for @achDailyStreak3.
  ///
  /// In en_GB, this message translates to:
  /// **'3-Day Streak'**
  String get achDailyStreak3;

  /// No description provided for @achDailyStreak3Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 3 days in a row'**
  String get achDailyStreak3Desc;

  /// No description provided for @achDailyStreak7.
  ///
  /// In en_GB, this message translates to:
  /// **'Perfect Week'**
  String get achDailyStreak7;

  /// No description provided for @achDailyStreak7Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 7 days in a row'**
  String get achDailyStreak7Desc;

  /// No description provided for @achDailyStreak14.
  ///
  /// In en_GB, this message translates to:
  /// **'Two Weeks'**
  String get achDailyStreak14;

  /// No description provided for @achDailyStreak14Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 14 days in a row'**
  String get achDailyStreak14Desc;

  /// No description provided for @achDailyStreak30.
  ///
  /// In en_GB, this message translates to:
  /// **'Legendary Month'**
  String get achDailyStreak30;

  /// No description provided for @achDailyStreak30Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 30 days in a row'**
  String get achDailyStreak30Desc;

  /// No description provided for @achDailyStreak60.
  ///
  /// In en_GB, this message translates to:
  /// **'Two Epic Months'**
  String get achDailyStreak60;

  /// No description provided for @achDailyStreak60Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 60 days in a row'**
  String get achDailyStreak60Desc;

  /// No description provided for @achDailyStreak100.
  ///
  /// In en_GB, this message translates to:
  /// **'Hundred Days'**
  String get achDailyStreak100;

  /// No description provided for @achDailyStreak100Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 100 days in a row'**
  String get achDailyStreak100Desc;

  /// No description provided for @achDailyStreak365.
  ///
  /// In en_GB, this message translates to:
  /// **'Full Year'**
  String get achDailyStreak365;

  /// No description provided for @achDailyStreak365Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge 365 days in a row'**
  String get achDailyStreak365Desc;

  /// No description provided for @achDailyFirst.
  ///
  /// In en_GB, this message translates to:
  /// **'First Challenge'**
  String get achDailyFirst;

  /// No description provided for @achDailyFirstDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete your first daily challenge'**
  String get achDailyFirstDesc;

  /// No description provided for @achDailyTotal10.
  ///
  /// In en_GB, this message translates to:
  /// **'Dedicated'**
  String get achDailyTotal10;

  /// No description provided for @achDailyTotal10Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 10 daily challenges'**
  String get achDailyTotal10Desc;

  /// No description provided for @achDailyTotal25.
  ///
  /// In en_GB, this message translates to:
  /// **'Consistent'**
  String get achDailyTotal25;

  /// No description provided for @achDailyTotal25Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 25 daily challenges'**
  String get achDailyTotal25Desc;

  /// No description provided for @achDailyTotal50.
  ///
  /// In en_GB, this message translates to:
  /// **'Disciplined'**
  String get achDailyTotal50;

  /// No description provided for @achDailyTotal50Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 50 daily challenges'**
  String get achDailyTotal50Desc;

  /// No description provided for @achDailyTotal100.
  ///
  /// In en_GB, this message translates to:
  /// **'Centenarian'**
  String get achDailyTotal100;

  /// No description provided for @achDailyTotal100Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 100 daily challenges'**
  String get achDailyTotal100Desc;

  /// No description provided for @achDailyTotal250.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Master'**
  String get achDailyTotal250;

  /// No description provided for @achDailyTotal250Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete 250 daily challenges'**
  String get achDailyTotal250Desc;

  /// No description provided for @achDailyFirstTry.
  ///
  /// In en_GB, this message translates to:
  /// **'First Try'**
  String get achDailyFirstTry;

  /// No description provided for @achDailyFirstTryDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Complete the daily challenge on the first try'**
  String get achDailyFirstTryDesc;

  /// No description provided for @streaks.
  ///
  /// In en_GB, this message translates to:
  /// **'Streaks'**
  String get streaks;

  /// No description provided for @social.
  ///
  /// In en_GB, this message translates to:
  /// **'Social'**
  String get social;

  /// No description provided for @noAchievementsInCategory.
  ///
  /// In en_GB, this message translates to:
  /// **'No achievements in this category'**
  String get noAchievementsInCategory;

  /// No description provided for @unlockedOn.
  ///
  /// In en_GB, this message translates to:
  /// **'Unlocked on'**
  String get unlockedOn;

  /// No description provided for @selectBoardSize.
  ///
  /// In en_GB, this message translates to:
  /// **'Select board size'**
  String get selectBoardSize;

  /// No description provided for @easyOneMinute.
  ///
  /// In en_GB, this message translates to:
  /// **'Easy - 1 minute'**
  String get easyOneMinute;

  /// No description provided for @mediumOneHalfMinutes.
  ///
  /// In en_GB, this message translates to:
  /// **'Medium - 1.5 minutes'**
  String get mediumOneHalfMinutes;

  /// No description provided for @hardTwoMinutes.
  ///
  /// In en_GB, this message translates to:
  /// **'Hard - 2 minutes'**
  String get hardTwoMinutes;

  /// No description provided for @exitQuestion.
  ///
  /// In en_GB, this message translates to:
  /// **'Exit?'**
  String get exitQuestion;

  /// No description provided for @exitWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'If you exit now, you will lose your progress.'**
  String get exitWarning;

  /// No description provided for @time.
  ///
  /// In en_GB, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @modeTapAutoValidate.
  ///
  /// In en_GB, this message translates to:
  /// **'Mode: Tap letter by letter (auto-validates)'**
  String get modeTapAutoValidate;

  /// No description provided for @modeDragLetters.
  ///
  /// In en_GB, this message translates to:
  /// **'Mode: Drag over letters'**
  String get modeDragLetters;

  /// No description provided for @modeTapTooltip.
  ///
  /// In en_GB, this message translates to:
  /// **'Mode: Tap (auto-validate)'**
  String get modeTapTooltip;

  /// No description provided for @modeDragTooltip.
  ///
  /// In en_GB, this message translates to:
  /// **'Mode: Drag'**
  String get modeDragTooltip;

  /// No description provided for @autoValidating.
  ///
  /// In en_GB, this message translates to:
  /// **'Auto-validating...'**
  String get autoValidating;

  /// No description provided for @gamePaused.
  ///
  /// In en_GB, this message translates to:
  /// **'GAME PAUSED'**
  String get gamePaused;

  /// No description provided for @wordAlreadyFound.
  ///
  /// In en_GB, this message translates to:
  /// **'Word already found'**
  String get wordAlreadyFound;

  /// No description provided for @wordInvalid.
  ///
  /// In en_GB, this message translates to:
  /// **'Invalid word'**
  String get wordInvalid;

  /// No description provided for @wordTooShort.
  ///
  /// In en_GB, this message translates to:
  /// **'Word too short (minimum 3 letters)'**
  String get wordTooShort;

  /// No description provided for @practice.
  ///
  /// In en_GB, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @streakStats.
  ///
  /// In en_GB, this message translates to:
  /// **'Streak Statistics'**
  String get streakStats;

  /// No description provided for @currentStreak.
  ///
  /// In en_GB, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @maxStreak.
  ///
  /// In en_GB, this message translates to:
  /// **'Best streak'**
  String get maxStreak;

  /// No description provided for @totalDailyChallenges.
  ///
  /// In en_GB, this message translates to:
  /// **'Total challenges completed'**
  String get totalDailyChallenges;

  /// No description provided for @streakAchievements.
  ///
  /// In en_GB, this message translates to:
  /// **'Streak Achievements'**
  String get streakAchievements;

  /// No description provided for @noAchievementsYet.
  ///
  /// In en_GB, this message translates to:
  /// **'No achievements unlocked yet'**
  String get noAchievementsYet;

  /// No description provided for @gridSize.
  ///
  /// In en_GB, this message translates to:
  /// **'{size} Grid'**
  String get gridSize;

  /// No description provided for @gamesPlayed.
  ///
  /// In en_GB, this message translates to:
  /// **'Games'**
  String get gamesPlayed;

  /// No description provided for @gamesWon.
  ///
  /// In en_GB, this message translates to:
  /// **'Won'**
  String get gamesWon;

  /// No description provided for @winRate.
  ///
  /// In en_GB, this message translates to:
  /// **'Win Rate'**
  String get winRate;

  /// No description provided for @totalWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Words'**
  String get totalWords;

  /// No description provided for @bestTime.
  ///
  /// In en_GB, this message translates to:
  /// **'Best time'**
  String get bestTime;

  /// No description provided for @averageTime.
  ///
  /// In en_GB, this message translates to:
  /// **'Avg. time'**
  String get averageTime;

  /// No description provided for @streak.
  ///
  /// In en_GB, this message translates to:
  /// **'Streaks'**
  String get streak;

  /// No description provided for @avgWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Avg words'**
  String get avgWords;

  /// No description provided for @hints.
  ///
  /// In en_GB, this message translates to:
  /// **'Hints'**
  String get hints;

  /// No description provided for @hint.
  ///
  /// In en_GB, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @noHintsAvailable.
  ///
  /// In en_GB, this message translates to:
  /// **'No hints available'**
  String get noHintsAvailable;

  /// No description provided for @hintWordNoPoints.
  ///
  /// In en_GB, this message translates to:
  /// **'This word was the hint and does not count for points'**
  String get hintWordNoPoints;

  /// No description provided for @searchingHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Searching hint...'**
  String get searchingHint;

  /// No description provided for @motivationSuccess1.
  ///
  /// In en_GB, this message translates to:
  /// **'Incredible! You\'re a word genius! 🎉'**
  String get motivationSuccess1;

  /// No description provided for @motivationSuccess2.
  ///
  /// In en_GB, this message translates to:
  /// **'Fantastic! Keep it up champion! 🏆'**
  String get motivationSuccess2;

  /// No description provided for @motivationSuccess3.
  ///
  /// In en_GB, this message translates to:
  /// **'Brilliant! You\'re on fire! 🔥'**
  String get motivationSuccess3;

  /// No description provided for @motivationSuccess4.
  ///
  /// In en_GB, this message translates to:
  /// **'Spectacular! Nothing stops you! ⚡'**
  String get motivationSuccess4;

  /// No description provided for @motivationSuccess5.
  ///
  /// In en_GB, this message translates to:
  /// **'Masterful! What a level! 🌟'**
  String get motivationSuccess5;

  /// No description provided for @motivationSuccess6.
  ///
  /// In en_GB, this message translates to:
  /// **'Amazing! You\'re unstoppable! 💪'**
  String get motivationSuccess6;

  /// No description provided for @motivationSuccess7.
  ///
  /// In en_GB, this message translates to:
  /// **'Great! You\'re like a rocket! 🚀'**
  String get motivationSuccess7;

  /// No description provided for @motivationSuccess8.
  ///
  /// In en_GB, this message translates to:
  /// **'Excellent! Keep shining! ✨'**
  String get motivationSuccess8;

  /// No description provided for @motivationSuccess9.
  ///
  /// In en_GB, this message translates to:
  /// **'Perfect! You\'re a machine! 🎯'**
  String get motivationSuccess9;

  /// No description provided for @motivationSuccess10.
  ///
  /// In en_GB, this message translates to:
  /// **'Wow! What talent! 🌈'**
  String get motivationSuccess10;

  /// No description provided for @motivationSuccess11.
  ///
  /// In en_GB, this message translates to:
  /// **'You\'re ace! Absolutely brilliant! 🎪'**
  String get motivationSuccess11;

  /// No description provided for @motivationSuccess12.
  ///
  /// In en_GB, this message translates to:
  /// **'Bravo! Worthy of a master! 📚'**
  String get motivationSuccess12;

  /// No description provided for @motivationSuccess13.
  ///
  /// In en_GB, this message translates to:
  /// **'Outstanding! Such precision! 🎨'**
  String get motivationSuccess13;

  /// No description provided for @motivationSuccess14.
  ///
  /// In en_GB, this message translates to:
  /// **'Magnificent! Pure skill! 💎'**
  String get motivationSuccess14;

  /// No description provided for @motivationSuccess15.
  ///
  /// In en_GB, this message translates to:
  /// **'Tremendous! What mastery! 👑'**
  String get motivationSuccess15;

  /// No description provided for @motivationSuccess16.
  ///
  /// In en_GB, this message translates to:
  /// **'Astonishing! You\'re a total pro! 🎮'**
  String get motivationSuccess16;

  /// No description provided for @motivationSuccess17.
  ///
  /// In en_GB, this message translates to:
  /// **'Brilliant! Pure intelligence! 🧠'**
  String get motivationSuccess17;

  /// No description provided for @motivationSuccess18.
  ///
  /// In en_GB, this message translates to:
  /// **'Formidable! Keep improving! 📈'**
  String get motivationSuccess18;

  /// No description provided for @motivationSuccess19.
  ///
  /// In en_GB, this message translates to:
  /// **'Sensational! What a level! 🏅'**
  String get motivationSuccess19;

  /// No description provided for @motivationSuccess20.
  ///
  /// In en_GB, this message translates to:
  /// **'Extraordinary! Carry on! 🌠'**
  String get motivationSuccess20;

  /// No description provided for @motivationSuccess21.
  ///
  /// In en_GB, this message translates to:
  /// **'That\'s how it\'s done! Closer to glory! 🎖️'**
  String get motivationSuccess21;

  /// No description provided for @motivationSuccess22.
  ///
  /// In en_GB, this message translates to:
  /// **'Keep going! You\'re smashing it! 💥'**
  String get motivationSuccess22;

  /// No description provided for @motivationSuccess23.
  ///
  /// In en_GB, this message translates to:
  /// **'Don\'t stop! You\'re unstoppable! 🦸'**
  String get motivationSuccess23;

  /// No description provided for @motivationSuccess24.
  ///
  /// In en_GB, this message translates to:
  /// **'Continue! You\'re on the right path! 🛤️'**
  String get motivationSuccess24;

  /// No description provided for @motivationSuccess25.
  ///
  /// In en_GB, this message translates to:
  /// **'Forward! Getting better each time! 📊'**
  String get motivationSuccess25;

  /// No description provided for @motivationSuccess26.
  ///
  /// In en_GB, this message translates to:
  /// **'You\'re doing brilliantly! Keep climbing! 🧗'**
  String get motivationSuccess26;

  /// No description provided for @motivationSuccess27.
  ///
  /// In en_GB, this message translates to:
  /// **'Yes! You\'re a legend! 🏰'**
  String get motivationSuccess27;

  /// No description provided for @motivationSuccess28.
  ///
  /// In en_GB, this message translates to:
  /// **'Go on! You\'re nailing it! 🎭'**
  String get motivationSuccess28;

  /// No description provided for @motivationSuccess29.
  ///
  /// In en_GB, this message translates to:
  /// **'Let\'s go! More victories ahead! 🏁'**
  String get motivationSuccess29;

  /// No description provided for @motivationSuccess30.
  ///
  /// In en_GB, this message translates to:
  /// **'Come on! You\'re already an expert! 🎓'**
  String get motivationSuccess30;

  /// No description provided for @motivationSuccess31.
  ///
  /// In en_GB, this message translates to:
  /// **'BOOM! That\'s a golden word! 💰'**
  String get motivationSuccess31;

  /// No description provided for @motivationSuccess32.
  ///
  /// In en_GB, this message translates to:
  /// **'BRILLIANT! Letters obey you! 🔮'**
  String get motivationSuccess32;

  /// No description provided for @motivationSuccess33.
  ///
  /// In en_GB, this message translates to:
  /// **'ZAP! Another one in the bag! 🎒'**
  String get motivationSuccess33;

  /// No description provided for @motivationSuccess34.
  ///
  /// In en_GB, this message translates to:
  /// **'CRACKING! What a word! ⚽'**
  String get motivationSuccess34;

  /// No description provided for @motivationSuccess35.
  ///
  /// In en_GB, this message translates to:
  /// **'BINGO! You\'re the king of the board! 👑'**
  String get motivationSuccess35;

  /// No description provided for @motivationSuccess36.
  ///
  /// In en_GB, this message translates to:
  /// **'POW! What a play! 🎲'**
  String get motivationSuccess36;

  /// No description provided for @motivationSuccess37.
  ///
  /// In en_GB, this message translates to:
  /// **'WOW! That deserves a medal! 🥇'**
  String get motivationSuccess37;

  /// No description provided for @motivationSuccess38.
  ///
  /// In en_GB, this message translates to:
  /// **'YEAH! You\'re on fire! 🔥'**
  String get motivationSuccess38;

  /// No description provided for @motivationSuccess39.
  ///
  /// In en_GB, this message translates to:
  /// **'BOOM SHAKALAKA! Unstoppable! 🏀'**
  String get motivationSuccess39;

  /// No description provided for @motivationSuccess40.
  ///
  /// In en_GB, this message translates to:
  /// **'GOAL! Pure magic! ✨'**
  String get motivationSuccess40;

  /// No description provided for @motivationSuccess41.
  ///
  /// In en_GB, this message translates to:
  /// **'Better every day! Keep growing! 🌱'**
  String get motivationSuccess41;

  /// No description provided for @motivationSuccess42.
  ///
  /// In en_GB, this message translates to:
  /// **'Your effort pays off! Well done! 🍎'**
  String get motivationSuccess42;

  /// No description provided for @motivationSuccess43.
  ///
  /// In en_GB, this message translates to:
  /// **'You did it! You can do anything! 🌟'**
  String get motivationSuccess43;

  /// No description provided for @motivationSuccess44.
  ///
  /// In en_GB, this message translates to:
  /// **'What evolution! Admirable! 🦋'**
  String get motivationSuccess44;

  /// No description provided for @motivationSuccess45.
  ///
  /// In en_GB, this message translates to:
  /// **'Improving day by day! Brilliant! 📅'**
  String get motivationSuccess45;

  /// No description provided for @motivationSuccess46.
  ///
  /// In en_GB, this message translates to:
  /// **'Your dedication shows! Pride! 💪'**
  String get motivationSuccess46;

  /// No description provided for @motivationSuccess47.
  ///
  /// In en_GB, this message translates to:
  /// **'You\'re improving! Keep training! 🏋️'**
  String get motivationSuccess47;

  /// No description provided for @motivationSuccess48.
  ///
  /// In en_GB, this message translates to:
  /// **'What progress! Impressive! 📈'**
  String get motivationSuccess48;

  /// No description provided for @motivationSuccess49.
  ///
  /// In en_GB, this message translates to:
  /// **'Every achievement counts! Congrats! 🎊'**
  String get motivationSuccess49;

  /// No description provided for @motivationSuccess50.
  ///
  /// In en_GB, this message translates to:
  /// **'You\'re learning brilliantly! Carry on! 📖'**
  String get motivationSuccess50;

  /// No description provided for @motivationFailure1.
  ///
  /// In en_GB, this message translates to:
  /// **'Easy! Great ones fail too! 💪'**
  String get motivationFailure1;

  /// No description provided for @motivationFailure2.
  ///
  /// In en_GB, this message translates to:
  /// **'No worries! Keep trying! 🌟'**
  String get motivationFailure2;

  /// No description provided for @motivationFailure3.
  ///
  /// In en_GB, this message translates to:
  /// **'Cheer up! Next one will be better! 🌈'**
  String get motivationFailure3;

  /// No description provided for @motivationFailure4.
  ///
  /// In en_GB, this message translates to:
  /// **'Come on! You can do this! 💙'**
  String get motivationFailure4;

  /// No description provided for @motivationFailure5.
  ///
  /// In en_GB, this message translates to:
  /// **'Go! You\'re close to success! 🎯'**
  String get motivationFailure5;

  /// No description provided for @motivationFailure6.
  ///
  /// In en_GB, this message translates to:
  /// **'Let\'s go! Don\'t give up! 🦁'**
  String get motivationFailure6;

  /// No description provided for @motivationFailure7.
  ///
  /// In en_GB, this message translates to:
  /// **'Chin up! You\'re worth it! ⭐'**
  String get motivationFailure7;

  /// No description provided for @motivationFailure8.
  ///
  /// In en_GB, this message translates to:
  /// **'Carry on! Mistakes teach! 📚'**
  String get motivationFailure8;

  /// No description provided for @motivationFailure9.
  ///
  /// In en_GB, this message translates to:
  /// **'Forward! Every try counts! ➕'**
  String get motivationFailure9;

  /// No description provided for @motivationFailure10.
  ///
  /// In en_GB, this message translates to:
  /// **'Breathe! The next one is yours! 🌬️'**
  String get motivationFailure10;

  /// No description provided for @motivationFailure11.
  ///
  /// In en_GB, this message translates to:
  /// **'You learn from mistakes! Keep going! 🧠'**
  String get motivationFailure11;

  /// No description provided for @motivationFailure12.
  ///
  /// In en_GB, this message translates to:
  /// **'Every failure makes you stronger! 💪'**
  String get motivationFailure12;

  /// No description provided for @motivationFailure13.
  ///
  /// In en_GB, this message translates to:
  /// **'You learnt something new! Brilliant! 📖'**
  String get motivationFailure13;

  /// No description provided for @motivationFailure14.
  ///
  /// In en_GB, this message translates to:
  /// **'This is just practice! You\'re improving! 🎯'**
  String get motivationFailure14;

  /// No description provided for @motivationFailure15.
  ///
  /// In en_GB, this message translates to:
  /// **'No error, just experience! 🌱'**
  String get motivationFailure15;

  /// No description provided for @motivationFailure16.
  ///
  /// In en_GB, this message translates to:
  /// **'Making mistakes is human! Get up! 🦸'**
  String get motivationFailure16;

  /// No description provided for @motivationFailure17.
  ///
  /// In en_GB, this message translates to:
  /// **'Every attempt brings you closer! 🚀'**
  String get motivationFailure17;

  /// No description provided for @motivationFailure18.
  ///
  /// In en_GB, this message translates to:
  /// **'Champions fail too! 🏆'**
  String get motivationFailure18;

  /// No description provided for @motivationFailure19.
  ///
  /// In en_GB, this message translates to:
  /// **'Try another strategy! Trust yourself! 🔄'**
  String get motivationFailure19;

  /// No description provided for @motivationFailure20.
  ///
  /// In en_GB, this message translates to:
  /// **'It\'s okay to fail! Keep learning! 📚'**
  String get motivationFailure20;

  /// No description provided for @motivationFailure21.
  ///
  /// In en_GB, this message translates to:
  /// **'Next time you\'ll nail it! We trust you! 🎪'**
  String get motivationFailure21;

  /// No description provided for @motivationFailure22.
  ///
  /// In en_GB, this message translates to:
  /// **'Almost! You\'re so close! 🎯'**
  String get motivationFailure22;

  /// No description provided for @motivationFailure23.
  ///
  /// In en_GB, this message translates to:
  /// **'Oops! But you were so close! 😅'**
  String get motivationFailure23;

  /// No description provided for @motivationFailure24.
  ///
  /// In en_GB, this message translates to:
  /// **'No problem! Keep playing! 🎮'**
  String get motivationFailure24;

  /// No description provided for @motivationFailure25.
  ///
  /// In en_GB, this message translates to:
  /// **'Think differently! You can do it! 💭'**
  String get motivationFailure25;

  /// No description provided for @motivationFailure26.
  ///
  /// In en_GB, this message translates to:
  /// **'Take a deep breath! On to the next! 🌬️'**
  String get motivationFailure26;

  /// No description provided for @motivationFailure27.
  ///
  /// In en_GB, this message translates to:
  /// **'You have potential! Don\'t stop! 🌟'**
  String get motivationFailure27;

  /// No description provided for @motivationFailure28.
  ///
  /// In en_GB, this message translates to:
  /// **'Keep trying! You\'ll get it! 🔥'**
  String get motivationFailure28;

  /// No description provided for @motivationFailure29.
  ///
  /// In en_GB, this message translates to:
  /// **'Take a break! Come back stronger! ☕'**
  String get motivationFailure29;

  /// No description provided for @motivationFailure30.
  ///
  /// In en_GB, this message translates to:
  /// **'Don\'t stress! Relax and enjoy! 🧘'**
  String get motivationFailure30;

  /// No description provided for @motivationFailure31.
  ///
  /// In en_GB, this message translates to:
  /// **'Oops! The letters rebelled! 😂'**
  String get motivationFailure31;

  /// No description provided for @motivationFailure32.
  ///
  /// In en_GB, this message translates to:
  /// **'Ouch! That word was tough! 😅'**
  String get motivationFailure32;

  /// No description provided for @motivationFailure33.
  ///
  /// In en_GB, this message translates to:
  /// **'Hey! Even I make mistakes! 🤖'**
  String get motivationFailure33;

  /// No description provided for @motivationFailure34.
  ///
  /// In en_GB, this message translates to:
  /// **'Whoops! Nobody\'s perfect! 😊'**
  String get motivationFailure34;

  /// No description provided for @motivationFailure35.
  ///
  /// In en_GB, this message translates to:
  /// **'Blimey! That was complicated! 🤔'**
  String get motivationFailure35;

  /// No description provided for @motivationFailure36.
  ///
  /// In en_GB, this message translates to:
  /// **'Darn! But you were close! 😬'**
  String get motivationFailure36;

  /// No description provided for @motivationFailure37.
  ///
  /// In en_GB, this message translates to:
  /// **'Argh! Words are tricky! 🏴‍☠️'**
  String get motivationFailure37;

  /// No description provided for @motivationFailure38.
  ///
  /// In en_GB, this message translates to:
  /// **'Crikey! The dictionary is cruel! 📕'**
  String get motivationFailure38;

  /// No description provided for @motivationFailure39.
  ///
  /// In en_GB, this message translates to:
  /// **'Ugh! I didn\'t know that one either! 🤷'**
  String get motivationFailure39;

  /// No description provided for @motivationFailure40.
  ///
  /// In en_GB, this message translates to:
  /// **'Blimey! What a difficult word! 😵'**
  String get motivationFailure40;

  /// No description provided for @motivationFailure41.
  ///
  /// In en_GB, this message translates to:
  /// **'Get up! Great ones keep going! 🥊'**
  String get motivationFailure41;

  /// No description provided for @motivationFailure42.
  ///
  /// In en_GB, this message translates to:
  /// **'Shake it off! Let\'s go! 🧹'**
  String get motivationFailure42;

  /// No description provided for @motivationFailure43.
  ///
  /// In en_GB, this message translates to:
  /// **'Persisting is brave! You\'re worth it! 🛡️'**
  String get motivationFailure43;

  /// No description provided for @motivationFailure44.
  ///
  /// In en_GB, this message translates to:
  /// **'Falling is fine! Getting up is better! 🌅'**
  String get motivationFailure44;

  /// No description provided for @motivationFailure45.
  ///
  /// In en_GB, this message translates to:
  /// **'Keep fighting! You\'re a warrior! ⚔️'**
  String get motivationFailure45;

  /// No description provided for @motivationFailure46.
  ///
  /// In en_GB, this message translates to:
  /// **'Don\'t give up! Success is coming! 🏅'**
  String get motivationFailure46;

  /// No description provided for @motivationFailure47.
  ///
  /// In en_GB, this message translates to:
  /// **'Start again! With more strength! 🔁'**
  String get motivationFailure47;

  /// No description provided for @motivationFailure48.
  ///
  /// In en_GB, this message translates to:
  /// **'Breathe! Reorganise! Attack! 🎯'**
  String get motivationFailure48;

  /// No description provided for @motivationFailure49.
  ///
  /// In en_GB, this message translates to:
  /// **'This is just a bump! Keep going! 🛣️'**
  String get motivationFailure49;

  /// No description provided for @motivationFailure50.
  ///
  /// In en_GB, this message translates to:
  /// **'Your moment will come! Have faith! 🙏'**
  String get motivationFailure50;

  /// No description provided for @selectAvatar.
  ///
  /// In en_GB, this message translates to:
  /// **'Please select an avatar'**
  String get selectAvatar;

  /// No description provided for @singlePlayerMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Solo Mode'**
  String get singlePlayerMode;

  /// No description provided for @chooseSinglePlayerMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Choose Your Solo Mode'**
  String get chooseSinglePlayerMode;

  /// No description provided for @classicMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Classic'**
  String get classicMode;

  /// No description provided for @classicModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Timed with bonus words'**
  String get classicModeDesc;

  /// No description provided for @infiniteMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Infinite'**
  String get infiniteMode;

  /// No description provided for @infiniteModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'No time limit, switch boards freely'**
  String get infiniteModeDesc;

  /// No description provided for @explorerMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Explorer'**
  String get explorerMode;

  /// No description provided for @explorerModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Find all possible words'**
  String get explorerModeDesc;

  /// No description provided for @bonusWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Bonus Words'**
  String get bonusWords;

  /// No description provided for @singlePlayerDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play solo with different challenges'**
  String get singlePlayerDesc;

  /// No description provided for @bonusWordFound.
  ///
  /// In en_GB, this message translates to:
  /// **'Bonus Word!'**
  String get bonusWordFound;

  /// No description provided for @noTimeLimit.
  ///
  /// In en_GB, this message translates to:
  /// **'No time limit'**
  String get noTimeLimit;

  /// No description provided for @newBoard.
  ///
  /// In en_GB, this message translates to:
  /// **'New Board'**
  String get newBoard;

  /// No description provided for @wordsAvailable.
  ///
  /// In en_GB, this message translates to:
  /// **'Words available'**
  String get wordsAvailable;

  /// No description provided for @totalScore.
  ///
  /// In en_GB, this message translates to:
  /// **'Total score'**
  String get totalScore;

  /// No description provided for @exitWarningWithSave.
  ///
  /// In en_GB, this message translates to:
  /// **'Exit? Your progress will be saved to statistics.'**
  String get exitWarningWithSave;

  /// No description provided for @categoryComplete.
  ///
  /// In en_GB, this message translates to:
  /// **'Category complete!'**
  String get categoryComplete;

  /// No description provided for @preparingBoard.
  ///
  /// In en_GB, this message translates to:
  /// **'Preparing board...'**
  String get preparingBoard;

  /// No description provided for @analyzingWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Analysing possible words'**
  String get analyzingWords;

  /// No description provided for @finishGame.
  ///
  /// In en_GB, this message translates to:
  /// **'Finish Game'**
  String get finishGame;

  /// No description provided for @allAvailableWords.
  ///
  /// In en_GB, this message translates to:
  /// **'All Available Words'**
  String get allAvailableWords;

  /// No description provided for @awesome.
  ///
  /// In en_GB, this message translates to:
  /// **'Awesome!'**
  String get awesome;

  /// No description provided for @practiceStats.
  ///
  /// In en_GB, this message translates to:
  /// **'Practice Stats'**
  String get practiceStats;

  /// No description provided for @wordAchievements.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Achievements'**
  String get wordAchievements;

  /// No description provided for @wordAchievementsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'These achievements unlock by finding words in practice mode'**
  String get wordAchievementsDesc;

  /// No description provided for @finish.
  ///
  /// In en_GB, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @finishGameConfirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Do you want to finish the game and see the missing words?'**
  String get finishGameConfirm;

  /// No description provided for @viewMissingWords.
  ///
  /// In en_GB, this message translates to:
  /// **'View Missing Words'**
  String get viewMissingWords;

  /// No description provided for @missingWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Missing Words'**
  String get missingWords;

  /// No description provided for @wordsOfLength.
  ///
  /// In en_GB, this message translates to:
  /// **'Words of length'**
  String get wordsOfLength;

  /// No description provided for @boardSize.
  ///
  /// In en_GB, this message translates to:
  /// **'Board size'**
  String get boardSize;

  /// No description provided for @availableWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Available words'**
  String get availableWords;

  /// No description provided for @boardWordsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Words on the board'**
  String get boardWordsTitle;

  /// No description provided for @minWordsAvailable.
  ///
  /// In en_GB, this message translates to:
  /// **'Minimum available words'**
  String get minWordsAvailable;

  /// No description provided for @totalBoardWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Total words on the board'**
  String get totalBoardWords;

  /// No description provided for @explorerFound.
  ///
  /// In en_GB, this message translates to:
  /// **'Found'**
  String get explorerFound;

  /// No description provided for @explorerMissingTarget.
  ///
  /// In en_GB, this message translates to:
  /// **'Missing (target)'**
  String get explorerMissingTarget;

  /// No description provided for @explorerExtra.
  ///
  /// In en_GB, this message translates to:
  /// **'Extra on board'**
  String get explorerExtra;

  /// No description provided for @explorerTotal.
  ///
  /// In en_GB, this message translates to:
  /// **'total'**
  String get explorerTotal;

  /// No description provided for @foundAllWords.
  ///
  /// In en_GB, this message translates to:
  /// **'You found all the words!'**
  String get foundAllWords;

  /// No description provided for @foundWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Found words'**
  String get foundWords;

  /// No description provided for @exitGame.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave the game?'**
  String get exitGame;

  /// No description provided for @exitGameWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'If you leave now, you will abandon the game.'**
  String get exitGameWarning;

  /// No description provided for @allWordsFound.
  ///
  /// In en_GB, this message translates to:
  /// **'You found all the words!'**
  String get allWordsFound;

  /// No description provided for @hintNoStats.
  ///
  /// In en_GB, this message translates to:
  /// **'(Not counted in stats)'**
  String get hintNoStats;

  /// No description provided for @roundBreak.
  ///
  /// In en_GB, this message translates to:
  /// **'BREAK'**
  String get roundBreak;

  /// No description provided for @nextRoundSoon.
  ///
  /// In en_GB, this message translates to:
  /// **'Next round in a few seconds...'**
  String get nextRoundSoon;

  /// No description provided for @roundNumber.
  ///
  /// In en_GB, this message translates to:
  /// **'Round'**
  String get roundNumber;

  /// No description provided for @playerIdError.
  ///
  /// In en_GB, this message translates to:
  /// **'Error: Invalid player ID'**
  String get playerIdError;

  /// No description provided for @rankingsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Rankings'**
  String get rankingsTitle;

  /// No description provided for @rankingsGlobal.
  ///
  /// In en_GB, this message translates to:
  /// **'Global'**
  String get rankingsGlobal;

  /// No description provided for @rankingsDaily.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get rankingsDaily;

  /// No description provided for @rankingsMyLeague.
  ///
  /// In en_GB, this message translates to:
  /// **'ELO ranking'**
  String get rankingsMyLeague;

  /// No description provided for @rankingsNoData.
  ///
  /// In en_GB, this message translates to:
  /// **'No ranking data yet.\nPlay a game to appear here!'**
  String get rankingsNoData;

  /// No description provided for @rankingsMyPosition.
  ///
  /// In en_GB, this message translates to:
  /// **'My position'**
  String get rankingsMyPosition;

  /// No description provided for @rankingsLoadError.
  ///
  /// In en_GB, this message translates to:
  /// **'Could not load ranking'**
  String get rankingsLoadError;

  /// No description provided for @rankingsRetry.
  ///
  /// In en_GB, this message translates to:
  /// **'Retry'**
  String get rankingsRetry;

  /// No description provided for @rankingsNoDailyYet.
  ///
  /// In en_GB, this message translates to:
  /// **'No one has completed the challenge this season yet'**
  String get rankingsNoDailyYet;

  /// No description provided for @rankingsNoPlayersYet.
  ///
  /// In en_GB, this message translates to:
  /// **'No players in this ranking yet'**
  String get rankingsNoPlayersYet;

  /// No description provided for @rankingsYourPosition.
  ///
  /// In en_GB, this message translates to:
  /// **'Your position'**
  String get rankingsYourPosition;

  /// No description provided for @rankingsNoPosition.
  ///
  /// In en_GB, this message translates to:
  /// **'No position yet'**
  String get rankingsNoPosition;

  /// No description provided for @rankingsPtsToday.
  ///
  /// In en_GB, this message translates to:
  /// **'pts this week'**
  String get rankingsPtsToday;

  /// No description provided for @rankingsPtsSeason.
  ///
  /// In en_GB, this message translates to:
  /// **'pts season'**
  String get rankingsPtsSeason;

  /// No description provided for @rankingsLeagueThresholdsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'ELO per level'**
  String get rankingsLeagueThresholdsTitle;

  /// No description provided for @rankingsPtsShort.
  ///
  /// In en_GB, this message translates to:
  /// **'pts'**
  String get rankingsPtsShort;

  /// No description provided for @rankingsLeague.
  ///
  /// In en_GB, this message translates to:
  /// **'League'**
  String get rankingsLeague;

  /// No description provided for @rankingsActiveSeason.
  ///
  /// In en_GB, this message translates to:
  /// **'Active season'**
  String get rankingsActiveSeason;

  /// No description provided for @rankingsAttempt.
  ///
  /// In en_GB, this message translates to:
  /// **'attempt'**
  String get rankingsAttempt;

  /// No description provided for @rankingsDaily7d.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get rankingsDaily7d;

  /// No description provided for @rankingsPtsChallenge.
  ///
  /// In en_GB, this message translates to:
  /// **'challenge pts'**
  String get rankingsPtsChallenge;

  /// No description provided for @rankingsChallengeDays.
  ///
  /// In en_GB, this message translates to:
  /// **'challenges'**
  String get rankingsChallengeDays;

  /// No description provided for @rankingsChallengeBest.
  ///
  /// In en_GB, this message translates to:
  /// **'best'**
  String get rankingsChallengeBest;

  /// No description provided for @rankingsChallengePerfect.
  ///
  /// In en_GB, this message translates to:
  /// **'perfect'**
  String get rankingsChallengePerfect;

  /// No description provided for @rankingsChallengeSeasonInfo.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily challenge points add up all season long. The TOP 3 of each language earn a badge.'**
  String get rankingsChallengeSeasonInfo;

  /// No description provided for @badgesGlobalSection.
  ///
  /// In en_GB, this message translates to:
  /// **'Global ranking'**
  String get badgesGlobalSection;

  /// No description provided for @badgesChallengeSection.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily challenge'**
  String get badgesChallengeSection;

  /// No description provided for @leagueClay.
  ///
  /// In en_GB, this message translates to:
  /// **'Clay'**
  String get leagueClay;

  /// No description provided for @leagueBronze.
  ///
  /// In en_GB, this message translates to:
  /// **'Bronze'**
  String get leagueBronze;

  /// No description provided for @leagueSilver.
  ///
  /// In en_GB, this message translates to:
  /// **'Silver'**
  String get leagueSilver;

  /// No description provided for @leagueGold.
  ///
  /// In en_GB, this message translates to:
  /// **'Gold'**
  String get leagueGold;

  /// No description provided for @leagueSapphire.
  ///
  /// In en_GB, this message translates to:
  /// **'Sapphire'**
  String get leagueSapphire;

  /// No description provided for @leagueMaster.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA Master'**
  String get leagueMaster;

  /// No description provided for @showBoard.
  ///
  /// In en_GB, this message translates to:
  /// **'Show board'**
  String get showBoard;

  /// No description provided for @showWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Show words'**
  String get showWords;

  /// No description provided for @shareProfile.
  ///
  /// In en_GB, this message translates to:
  /// **'Share profile'**
  String get shareProfile;

  /// No description provided for @shareResults.
  ///
  /// In en_GB, this message translates to:
  /// **'Share result'**
  String get shareResults;

  /// No description provided for @minLettersHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Minimum 3 letters'**
  String get minLettersHint;

  /// No description provided for @duel_hub_realtime_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Rooms with friends'**
  String get duel_hub_realtime_title;

  /// No description provided for @duel_hub_realtime_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play live with rooms and QR'**
  String get duel_hub_realtime_desc;

  /// No description provided for @duel_hub_duel_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Duel'**
  String get duel_hub_duel_title;

  /// No description provided for @duel_hub_duel_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge a friend, play anytime'**
  String get duel_hub_duel_desc;

  /// No description provided for @duel_inbox_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Duels'**
  String get duel_inbox_title;

  /// No description provided for @duel_tab_received.
  ///
  /// In en_GB, this message translates to:
  /// **'Received'**
  String get duel_tab_received;

  /// No description provided for @duel_tab_sent.
  ///
  /// In en_GB, this message translates to:
  /// **'Sent'**
  String get duel_tab_sent;

  /// No description provided for @duel_tab_history.
  ///
  /// In en_GB, this message translates to:
  /// **'History'**
  String get duel_tab_history;

  /// No description provided for @duel_empty_received.
  ///
  /// In en_GB, this message translates to:
  /// **'No pending challenges'**
  String get duel_empty_received;

  /// No description provided for @duel_empty_sent.
  ///
  /// In en_GB, this message translates to:
  /// **'You haven\'t sent any challenges'**
  String get duel_empty_sent;

  /// No description provided for @duel_empty_history.
  ///
  /// In en_GB, this message translates to:
  /// **'You haven\'t finished any duels yet'**
  String get duel_empty_history;

  /// No description provided for @duel_new_button.
  ///
  /// In en_GB, this message translates to:
  /// **'New duel'**
  String get duel_new_button;

  /// No description provided for @duel_waiting_opponent.
  ///
  /// In en_GB, this message translates to:
  /// **'Waiting for opponent'**
  String get duel_waiting_opponent;

  /// No description provided for @duel_your_move.
  ///
  /// In en_GB, this message translates to:
  /// **'Your move!'**
  String get duel_your_move;

  /// No description provided for @duel_expires_in.
  ///
  /// In en_GB, this message translates to:
  /// **'Expires in {time}'**
  String get duel_expires_in;

  /// No description provided for @duel_expired.
  ///
  /// In en_GB, this message translates to:
  /// **'Expired'**
  String get duel_expired;

  /// No description provided for @duel_vs.
  ///
  /// In en_GB, this message translates to:
  /// **'vs'**
  String get duel_vs;

  /// No description provided for @duel_create_instruction.
  ///
  /// In en_GB, this message translates to:
  /// **'Get your best score. Your opponent will play this same board.'**
  String get duel_create_instruction;

  /// No description provided for @duel_share_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge ready!'**
  String get duel_share_title;

  /// No description provided for @duel_share_body.
  ///
  /// In en_GB, this message translates to:
  /// **'I challenge you on LETRIXA. Can you beat my score? {link}'**
  String get duel_share_body;

  /// No description provided for @duel_share_button.
  ///
  /// In en_GB, this message translates to:
  /// **'Share challenge'**
  String get duel_share_button;

  /// No description provided for @duel_link_copied.
  ///
  /// In en_GB, this message translates to:
  /// **'Link copied'**
  String get duel_link_copied;

  /// No description provided for @duel_target_score.
  ///
  /// In en_GB, this message translates to:
  /// **'Score to beat: {score}'**
  String get duel_target_score;

  /// No description provided for @duel_no_target.
  ///
  /// In en_GB, this message translates to:
  /// **'Set the highest score'**
  String get duel_no_target;

  /// No description provided for @duel_results_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Duel result'**
  String get duel_results_title;

  /// No description provided for @duel_results_win.
  ///
  /// In en_GB, this message translates to:
  /// **'You won!'**
  String get duel_results_win;

  /// No description provided for @duel_results_lose.
  ///
  /// In en_GB, this message translates to:
  /// **'You lost'**
  String get duel_results_lose;

  /// No description provided for @duel_results_draw.
  ///
  /// In en_GB, this message translates to:
  /// **'Draw!'**
  String get duel_results_draw;

  /// No description provided for @duel_results_your_score.
  ///
  /// In en_GB, this message translates to:
  /// **'You'**
  String get duel_results_your_score;

  /// No description provided for @duel_results_opponent_score.
  ///
  /// In en_GB, this message translates to:
  /// **'{name}'**
  String get duel_results_opponent_score;

  /// No description provided for @duel_results_longest_word.
  ///
  /// In en_GB, this message translates to:
  /// **'Longest word'**
  String get duel_results_longest_word;

  /// No description provided for @duel_results_missed_words.
  ///
  /// In en_GB, this message translates to:
  /// **'Words you missed'**
  String get duel_results_missed_words;

  /// No description provided for @duel_results_rematch.
  ///
  /// In en_GB, this message translates to:
  /// **'Rematch'**
  String get duel_results_rematch;

  /// No description provided for @duel_results_record.
  ///
  /// In en_GB, this message translates to:
  /// **'{wins}-{losses} vs {name}'**
  String get duel_results_record;

  /// No description provided for @duel_stats_played.
  ///
  /// In en_GB, this message translates to:
  /// **'Played'**
  String get duel_stats_played;

  /// No description provided for @duel_stats_wins.
  ///
  /// In en_GB, this message translates to:
  /// **'Wins'**
  String get duel_stats_wins;

  /// No description provided for @duel_stats_losses.
  ///
  /// In en_GB, this message translates to:
  /// **'Losses'**
  String get duel_stats_losses;

  /// No description provided for @duel_stats_draws.
  ///
  /// In en_GB, this message translates to:
  /// **'Draws'**
  String get duel_stats_draws;

  /// No description provided for @duel_stats_current_streak.
  ///
  /// In en_GB, this message translates to:
  /// **'Streak'**
  String get duel_stats_current_streak;

  /// No description provided for @duel_stats_best_streak.
  ///
  /// In en_GB, this message translates to:
  /// **'Best streak'**
  String get duel_stats_best_streak;

  /// No description provided for @duel_stats_winrate.
  ///
  /// In en_GB, this message translates to:
  /// **'{rate}% win rate'**
  String get duel_stats_winrate;

  /// No description provided for @duel_stats_empty_hint.
  ///
  /// In en_GB, this message translates to:
  /// **'Play your first duel to get started'**
  String get duel_stats_empty_hint;

  /// No description provided for @duel_expiry_notice.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge expires after 6 days if nobody plays it'**
  String get duel_expiry_notice;

  /// No description provided for @ach_duel_first_title.
  ///
  /// In en_GB, this message translates to:
  /// **'First Duel'**
  String get ach_duel_first_title;

  /// No description provided for @ach_duel_first_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play your first duel'**
  String get ach_duel_first_desc;

  /// No description provided for @ach_duel_win_title.
  ///
  /// In en_GB, this message translates to:
  /// **'First Win'**
  String get ach_duel_win_title;

  /// No description provided for @ach_duel_win_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win your first duel'**
  String get ach_duel_win_desc;

  /// No description provided for @ach_duel_streak_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Unstoppable'**
  String get ach_duel_streak_title;

  /// No description provided for @ach_duel_streak_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 3 duels in a row'**
  String get ach_duel_streak_desc;

  /// No description provided for @ach_duel_challenger_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenger'**
  String get ach_duel_challenger_title;

  /// No description provided for @ach_duel_challenger_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Send 10 challenges'**
  String get ach_duel_challenger_desc;

  /// No description provided for @ach_duel_master_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Duel Master'**
  String get ach_duel_master_title;

  /// No description provided for @ach_duel_master_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win 25 duels'**
  String get ach_duel_master_desc;

  /// No description provided for @achCategoryBot.
  ///
  /// In en_GB, this message translates to:
  /// **'Bots'**
  String get achCategoryBot;

  /// No description provided for @ach_bot_first_title.
  ///
  /// In en_GB, this message translates to:
  /// **'First Bot Down!'**
  String get ach_bot_first_title;

  /// No description provided for @ach_bot_first_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Win your first game against a bot'**
  String get ach_bot_first_desc;

  /// No description provided for @ach_bot_wins_10_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Bot Hunter'**
  String get ach_bot_wins_10_title;

  /// No description provided for @ach_bot_wins_10_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Beat bots 10 times'**
  String get ach_bot_wins_10_desc;

  /// No description provided for @ach_bot_wins_25_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Machine Tamer'**
  String get ach_bot_wins_25_title;

  /// No description provided for @ach_bot_wins_25_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Beat bots 25 times'**
  String get ach_bot_wins_25_desc;

  /// No description provided for @ach_bot_expert_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Brilliant Mind'**
  String get ach_bot_expert_title;

  /// No description provided for @ach_bot_expert_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Beat an expert-level bot'**
  String get ach_bot_expert_desc;

  /// No description provided for @ach_bot_perfect_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Three Stars!'**
  String get ach_bot_perfect_title;

  /// No description provided for @ach_bot_perfect_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Earn 3 stars against a bot'**
  String get ach_bot_perfect_desc;

  /// No description provided for @ach_bot_stars_25_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Star Collector'**
  String get ach_bot_stars_25_title;

  /// No description provided for @ach_bot_stars_25_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Collect 25 stars against bots'**
  String get ach_bot_stars_25_desc;

  /// No description provided for @ach_bot_defeat_all_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Full Library'**
  String get ach_bot_defeat_all_title;

  /// No description provided for @ach_bot_defeat_all_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Beat all 17 bots'**
  String get ach_bot_defeat_all_desc;

  /// No description provided for @ach_bot_stars_all_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Master of Letters'**
  String get ach_bot_stars_all_title;

  /// No description provided for @ach_bot_stars_all_desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Earn all 3 stars on all 17 bots'**
  String get ach_bot_stars_all_desc;

  /// No description provided for @botSelectTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Play vs BOT'**
  String get botSelectTitle;

  /// No description provided for @botSelectSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Choose your opponent'**
  String get botSelectSubtitle;

  /// No description provided for @botLevelEasy.
  ///
  /// In en_GB, this message translates to:
  /// **'Easy'**
  String get botLevelEasy;

  /// No description provided for @botLevelMedium.
  ///
  /// In en_GB, this message translates to:
  /// **'Medium'**
  String get botLevelMedium;

  /// No description provided for @botLevelHard.
  ///
  /// In en_GB, this message translates to:
  /// **'Advanced'**
  String get botLevelHard;

  /// No description provided for @botLevelExpert.
  ///
  /// In en_GB, this message translates to:
  /// **'Expert'**
  String get botLevelExpert;

  /// No description provided for @botLockedMsg.
  ///
  /// In en_GB, this message translates to:
  /// **'Available with Premium'**
  String get botLockedMsg;

  /// No description provided for @botComingSoon.
  ///
  /// In en_GB, this message translates to:
  /// **'Coming very soon!'**
  String get botComingSoon;

  /// No description provided for @botRound.
  ///
  /// In en_GB, this message translates to:
  /// **'Round'**
  String get botRound;

  /// No description provided for @botStart.
  ///
  /// In en_GB, this message translates to:
  /// **'Start'**
  String get botStart;

  /// No description provided for @botNextRound.
  ///
  /// In en_GB, this message translates to:
  /// **'Next round'**
  String get botNextRound;

  /// No description provided for @botYou.
  ///
  /// In en_GB, this message translates to:
  /// **'You'**
  String get botYou;

  /// No description provided for @botYouWin.
  ///
  /// In en_GB, this message translates to:
  /// **'You win!'**
  String get botYouWin;

  /// No description provided for @botYouLose.
  ///
  /// In en_GB, this message translates to:
  /// **'You lose'**
  String get botYouLose;

  /// No description provided for @botDraw.
  ///
  /// In en_GB, this message translates to:
  /// **'Draw!'**
  String get botDraw;

  /// No description provided for @botPlayAgain.
  ///
  /// In en_GB, this message translates to:
  /// **'Play again'**
  String get botPlayAgain;

  /// No description provided for @botExit.
  ///
  /// In en_GB, this message translates to:
  /// **'Exit'**
  String get botExit;

  /// No description provided for @botRounds.
  ///
  /// In en_GB, this message translates to:
  /// **'Rounds'**
  String get botRounds;

  /// No description provided for @botMinutes.
  ///
  /// In en_GB, this message translates to:
  /// **'Minutes per round'**
  String get botMinutes;

  /// No description provided for @botPlay.
  ///
  /// In en_GB, this message translates to:
  /// **'Play'**
  String get botPlay;

  /// No description provided for @botGamesPlayed.
  ///
  /// In en_GB, this message translates to:
  /// **'Played'**
  String get botGamesPlayed;

  /// No description provided for @botGamesWon.
  ///
  /// In en_GB, this message translates to:
  /// **'Won'**
  String get botGamesWon;

  /// No description provided for @botLevel.
  ///
  /// In en_GB, this message translates to:
  /// **'Level'**
  String get botLevel;

  /// No description provided for @botMaxLevel.
  ///
  /// In en_GB, this message translates to:
  /// **'MAX LEVEL'**
  String get botMaxLevel;

  /// No description provided for @botLevelUp.
  ///
  /// In en_GB, this message translates to:
  /// **'LEVEL UP!'**
  String get botLevelUp;

  /// No description provided for @duel_onb_1_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge your friends'**
  String get duel_onb_1_title;

  /// No description provided for @duel_onb_1_body.
  ///
  /// In en_GB, this message translates to:
  /// **'Create a board and challenge anyone with a link.'**
  String get duel_onb_1_body;

  /// No description provided for @duel_onb_2_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Same board, same time'**
  String get duel_onb_2_title;

  /// No description provided for @duel_onb_2_body.
  ///
  /// In en_GB, this message translates to:
  /// **'Your opponent plays the exact same board. Highest score wins.'**
  String get duel_onb_2_body;

  /// No description provided for @duel_onb_3_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Endless rematches'**
  String get duel_onb_3_title;

  /// No description provided for @duel_onb_3_body.
  ///
  /// In en_GB, this message translates to:
  /// **'When you finish, send the challenge back with one tap.'**
  String get duel_onb_3_body;

  /// No description provided for @duel_onb_skip.
  ///
  /// In en_GB, this message translates to:
  /// **'Skip'**
  String get duel_onb_skip;

  /// No description provided for @duel_onb_done.
  ///
  /// In en_GB, this message translates to:
  /// **'Start!'**
  String get duel_onb_done;

  /// No description provided for @duel_config_language.
  ///
  /// In en_GB, this message translates to:
  /// **'Language'**
  String get duel_config_language;

  /// No description provided for @duel_config_size.
  ///
  /// In en_GB, this message translates to:
  /// **'Board size'**
  String get duel_config_size;

  /// No description provided for @duel_config_time.
  ///
  /// In en_GB, this message translates to:
  /// **'Time limit'**
  String get duel_config_time;

  /// No description provided for @duel_creating_words.
  ///
  /// In en_GB, this message translates to:
  /// **'Computing words...'**
  String get duel_creating_words;

  /// No description provided for @duel_creating_link.
  ///
  /// In en_GB, this message translates to:
  /// **'Creating link...'**
  String get duel_creating_link;

  /// No description provided for @duel_creating_done.
  ///
  /// In en_GB, this message translates to:
  /// **'Ready!'**
  String get duel_creating_done;

  /// No description provided for @duel_premium_dialog_title.
  ///
  /// In en_GB, this message translates to:
  /// **'Premium feature'**
  String get duel_premium_dialog_title;

  /// No description provided for @duel_premium_dialog_body.
  ///
  /// In en_GB, this message translates to:
  /// **'This option is available only with LETRIXA Premium.'**
  String get duel_premium_dialog_body;

  /// No description provided for @duel_premium_dialog_cta.
  ///
  /// In en_GB, this message translates to:
  /// **'See Premium'**
  String get duel_premium_dialog_cta;

  /// No description provided for @duel_full_title.
  ///
  /// In en_GB, this message translates to:
  /// **'This challenge has already been accepted'**
  String get duel_full_title;

  /// No description provided for @duel_full_body.
  ///
  /// In en_GB, this message translates to:
  /// **'{name} already has an opponent. But you can challenge them back with a fresh board.'**
  String get duel_full_body;

  /// No description provided for @duel_full_challenge_back.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge {name}'**
  String get duel_full_challenge_back;

  /// No description provided for @updateAvailable.
  ///
  /// In en_GB, this message translates to:
  /// **'New version available'**
  String get updateAvailable;

  /// No description provided for @tapToUpdate.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap to update'**
  String get tapToUpdate;

  /// No description provided for @nameFieldHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Your name (4-8 characters)'**
  String get nameFieldHint;

  /// No description provided for @nameRankingCodeInfo.
  ///
  /// In en_GB, this message translates to:
  /// **'Your ranking name will have a unique code at the end'**
  String get nameRankingCodeInfo;

  /// No description provided for @checkAvailability.
  ///
  /// In en_GB, this message translates to:
  /// **'Check availability'**
  String get checkAvailability;

  /// No description provided for @retry.
  ///
  /// In en_GB, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @nameValidCheckIt.
  ///
  /// In en_GB, this message translates to:
  /// **'Valid name! Check if it\'s available'**
  String get nameValidCheckIt;

  /// No description provided for @checkingNameAvailability.
  ///
  /// In en_GB, this message translates to:
  /// **'Checking that your name doesn\'t exist...'**
  String get checkingNameAvailability;

  /// No description provided for @nameAvailablePrefix.
  ///
  /// In en_GB, this message translates to:
  /// **'Available! Your username:'**
  String get nameAvailablePrefix;

  /// No description provided for @nameCheckNoConnection.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t check. Is there a connection?'**
  String get nameCheckNoConnection;

  /// No description provided for @chooseConfirmUsername.
  ///
  /// In en_GB, this message translates to:
  /// **'Choose and confirm your username'**
  String get chooseConfirmUsername;

  /// No description provided for @simpleLevelBeginner.
  ///
  /// In en_GB, this message translates to:
  /// **'Beginner'**
  String get simpleLevelBeginner;

  /// No description provided for @simpleLevelAmateur.
  ///
  /// In en_GB, this message translates to:
  /// **'Amateur'**
  String get simpleLevelAmateur;

  /// No description provided for @simpleLevelExpert.
  ///
  /// In en_GB, this message translates to:
  /// **'Expert'**
  String get simpleLevelExpert;

  /// No description provided for @simpleLevelMaster.
  ///
  /// In en_GB, this message translates to:
  /// **'Master'**
  String get simpleLevelMaster;

  /// No description provided for @simpleLevelLegend.
  ///
  /// In en_GB, this message translates to:
  /// **'Legend'**
  String get simpleLevelLegend;

  /// No description provided for @leagueLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Level'**
  String get leagueLabel;

  /// No description provided for @remainingForLevel.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} to go for {level}'**
  String get remainingForLevel;

  /// No description provided for @dailySolved.
  ///
  /// In en_GB, this message translates to:
  /// **'Solved'**
  String get dailySolved;

  /// No description provided for @dailyFailed.
  ///
  /// In en_GB, this message translates to:
  /// **'Failed'**
  String get dailyFailed;

  /// No description provided for @dailyNotPlayed.
  ///
  /// In en_GB, this message translates to:
  /// **'Not played'**
  String get dailyNotPlayed;

  /// No description provided for @attemptN.
  ///
  /// In en_GB, this message translates to:
  /// **'Attempt {n}'**
  String get attemptN;

  /// No description provided for @attemptMissed.
  ///
  /// In en_GB, this message translates to:
  /// **'Missed'**
  String get attemptMissed;

  /// No description provided for @editNameMin6.
  ///
  /// In en_GB, this message translates to:
  /// **'Minimum 6 characters'**
  String get editNameMin6;

  /// No description provided for @editNameMax12.
  ///
  /// In en_GB, this message translates to:
  /// **'Maximum 12 characters'**
  String get editNameMax12;

  /// No description provided for @editNameOnlyAlnum.
  ///
  /// In en_GB, this message translates to:
  /// **'Only letters and numbers'**
  String get editNameOnlyAlnum;

  /// No description provided for @editNameRule.
  ///
  /// In en_GB, this message translates to:
  /// **'6-12 characters, letters and numbers, starts with a letter'**
  String get editNameRule;

  /// No description provided for @editNameTaken.
  ///
  /// In en_GB, this message translates to:
  /// **'That name is already taken'**
  String get editNameTaken;

  /// No description provided for @editNameInvalidFormat.
  ///
  /// In en_GB, this message translates to:
  /// **'Invalid name format'**
  String get editNameInvalidFormat;

  /// No description provided for @editNameNoConnection.
  ///
  /// In en_GB, this message translates to:
  /// **'No connection, couldn\'t update the name'**
  String get editNameNoConnection;

  /// No description provided for @leagueTier1.
  ///
  /// In en_GB, this message translates to:
  /// **'Initiate'**
  String get leagueTier1;

  /// No description provided for @leagueTier2.
  ///
  /// In en_GB, this message translates to:
  /// **'Apprentice'**
  String get leagueTier2;

  /// No description provided for @leagueTier3.
  ///
  /// In en_GB, this message translates to:
  /// **'Bronze'**
  String get leagueTier3;

  /// No description provided for @leagueTier4.
  ///
  /// In en_GB, this message translates to:
  /// **'Silver'**
  String get leagueTier4;

  /// No description provided for @leagueTier5.
  ///
  /// In en_GB, this message translates to:
  /// **'Gold'**
  String get leagueTier5;

  /// No description provided for @leagueTier6.
  ///
  /// In en_GB, this message translates to:
  /// **'Sapphire'**
  String get leagueTier6;

  /// No description provided for @nameMin4Chars.
  ///
  /// In en_GB, this message translates to:
  /// **'Minimum 4 characters'**
  String get nameMin4Chars;

  /// No description provided for @nameMax8Chars.
  ///
  /// In en_GB, this message translates to:
  /// **'Maximum 8 characters'**
  String get nameMax8Chars;

  /// No description provided for @nameMustStartLetter.
  ///
  /// In en_GB, this message translates to:
  /// **'Must start with a letter'**
  String get nameMustStartLetter;

  /// No description provided for @saveNameFailedGeneric.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t save the name'**
  String get saveNameFailedGeneric;

  /// No description provided for @fullName.
  ///
  /// In en_GB, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @nameFreeSuffixHint.
  ///
  /// In en_GB, this message translates to:
  /// **'4-8 characters. The suffix {suffix} can\'t be changed.'**
  String get nameFreeSuffixHint;

  /// No description provided for @premBenefitLeaguesTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Create custom leagues'**
  String get premBenefitLeaguesTitle;

  /// No description provided for @premBenefitLeaguesDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'A private invite-only league with your own leaderboard. Your friends join with a 6-character code even if they\'re free.'**
  String get premBenefitLeaguesDesc;

  /// No description provided for @premBenefitMultiTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer up to 10 players'**
  String get premBenefitMultiTitle;

  /// No description provided for @premBenefitMultiDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'The rooms you create hold up to 10 players (free users create rooms of 4).'**
  String get premBenefitMultiDesc;

  /// No description provided for @premBenefitNameTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Change your full name'**
  String get premBenefitNameTitle;

  /// No description provided for @premBenefitNameDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Edit your profile name without the random suffix (-XYZ). 6-12 characters as you like.'**
  String get premBenefitNameDesc;

  /// No description provided for @premBenefitUnlimitedTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Unlimited multiplayer games'**
  String get premBenefitUnlimitedTitle;

  /// No description provided for @premBenefitUnlimitedDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'No daily limit. Play as many games as you want every day.'**
  String get premBenefitUnlimitedDesc;

  /// No description provided for @premBenefitCloudTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Cloud sync'**
  String get premBenefitCloudTitle;

  /// No description provided for @premBenefitCloudDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Your progress, achievements and stats are saved in the cloud. You\'ll never lose your history even if you change phones.'**
  String get premBenefitCloudDesc;

  /// No description provided for @premBenefitNoAdsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'No ads'**
  String get premBenefitNoAdsTitle;

  /// No description provided for @premBenefitNoAdsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Enjoy the game without interruptions. No banners, no interstitials.'**
  String get premBenefitNoAdsDesc;

  /// No description provided for @premBenefitRestoreTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Restore across devices'**
  String get premBenefitRestoreTitle;

  /// No description provided for @premBenefitRestoreDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'When you reinstall the app or switch phones, restore all your progress with a single tap.'**
  String get premBenefitRestoreDesc;

  /// No description provided for @premBenefitOneTimeTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'One-time payment — 5 years valid'**
  String get premBenefitOneTimeTitle;

  /// No description provided for @premBenefitOneTimeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'No subscriptions. Pay once and enjoy the service for 5 full years.'**
  String get premBenefitOneTimeDesc;

  /// No description provided for @premWelcomeTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Welcome to Premium!'**
  String get premWelcomeTitle;

  /// No description provided for @premWelcomeSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'These are your new perks'**
  String get premWelcomeSubtitle;

  /// No description provided for @premWelcomeMultiDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Create big rooms to play with your friends.'**
  String get premWelcomeMultiDesc;

  /// No description provided for @premWelcomeLeaguesDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'A private invite-only league with its own leaderboard.'**
  String get premWelcomeLeaguesDesc;

  /// No description provided for @premWelcomeNameDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'You can edit your name without the random suffix. Go to Profile → tap the pencil next to your avatar.'**
  String get premWelcomeNameDesc;

  /// No description provided for @premWelcomeNoAdsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Goodbye to banners and interstitials.'**
  String get premWelcomeNoAdsDesc;

  /// No description provided for @premWelcomeSyncTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Cloud backup'**
  String get premWelcomeSyncTitle;

  /// No description provided for @premWelcomeSyncDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Your progress and achievements follow you to a new phone.'**
  String get premWelcomeSyncDesc;

  /// No description provided for @premPlayNow.
  ///
  /// In en_GB, this message translates to:
  /// **'Let\'s play!'**
  String get premPlayNow;

  /// No description provided for @premErrDeviceLimit.
  ///
  /// In en_GB, this message translates to:
  /// **'This purchase is already active on the maximum number of allowed devices.'**
  String get premErrDeviceLimit;

  /// No description provided for @premErrPurchaseFailed.
  ///
  /// In en_GB, this message translates to:
  /// **'Purchase failed: {code}'**
  String get premErrPurchaseFailed;

  /// No description provided for @premProcessing.
  ///
  /// In en_GB, this message translates to:
  /// **'Processing...'**
  String get premProcessing;

  /// No description provided for @premBuyCta.
  ///
  /// In en_GB, this message translates to:
  /// **'Go Premium · {price}'**
  String get premBuyCta;

  /// No description provided for @premUnavailable.
  ///
  /// In en_GB, this message translates to:
  /// **'Premium unavailable'**
  String get premUnavailable;

  /// No description provided for @premRestore.
  ///
  /// In en_GB, this message translates to:
  /// **'Restore purchase'**
  String get premRestore;

  /// No description provided for @premSecurePayment.
  ///
  /// In en_GB, this message translates to:
  /// **'Payment is processed securely through Google Play.'**
  String get premSecurePayment;

  /// No description provided for @premEmailTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter your email'**
  String get premEmailTitle;

  /// No description provided for @premEmailSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'We\'ll send you a 6-digit code to verify your identity.'**
  String get premEmailSubtitle;

  /// No description provided for @premSendCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Send code'**
  String get premSendCode;

  /// No description provided for @premOtpTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Verification code'**
  String get premOtpTitle;

  /// No description provided for @premOtpSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter the 6-digit code we sent to {email}.'**
  String get premOtpSubtitle;

  /// No description provided for @premVerifyCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Verify code'**
  String get premVerifyCode;

  /// No description provided for @premResendCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Resend code'**
  String get premResendCode;

  /// No description provided for @premAlreadyTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'You\'re already Premium!'**
  String get premAlreadyTitle;

  /// No description provided for @premAlreadySubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Your progress is synced and protected in the cloud. No limits.'**
  String get premAlreadySubtitle;

  /// No description provided for @premHeroTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Take your progress everywhere'**
  String get premHeroTitle;

  /// No description provided for @premHeroSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'With LETRIXA Premium, your progress, achievements and stats are never lost even if you change phones or reinstall the app.'**
  String get premHeroSubtitle;

  /// No description provided for @premWhatsIncluded.
  ///
  /// In en_GB, this message translates to:
  /// **'What\'s included in Premium?'**
  String get premWhatsIncluded;

  /// No description provided for @premOneTimePayment.
  ///
  /// In en_GB, this message translates to:
  /// **'One-time payment'**
  String get premOneTimePayment;

  /// No description provided for @premValidityNote.
  ///
  /// In en_GB, this message translates to:
  /// **'Valid for 5 years · No subscription'**
  String get premValidityNote;

  /// No description provided for @premActiveBadge.
  ///
  /// In en_GB, this message translates to:
  /// **'Premium active'**
  String get premActiveBadge;

  /// No description provided for @premErrSendCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Error sending the code. Check the email and try again.'**
  String get premErrSendCode;

  /// No description provided for @premErrInvalidCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Incorrect or expired code. Try again.'**
  String get premErrInvalidCode;

  /// No description provided for @premAccountLinked.
  ///
  /// In en_GB, this message translates to:
  /// **'Account linked and data synced. Premium requires a purchase on Google Play.'**
  String get premAccountLinked;

  /// No description provided for @lettersLower.
  ///
  /// In en_GB, this message translates to:
  /// **'letters'**
  String get lettersLower;

  /// No description provided for @tutBonusDailySub.
  ///
  /// In en_GB, this message translates to:
  /// **'up to 135 pts'**
  String get tutBonusDailySub;

  /// No description provided for @tutBonusWinLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Win a game'**
  String get tutBonusWinLabel;

  /// No description provided for @tutBonusWinSub.
  ///
  /// In en_GB, this message translates to:
  /// **'+30 to +40 pts'**
  String get tutBonusWinSub;

  /// No description provided for @tutBonusSpeedLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Speed'**
  String get tutBonusSpeedLabel;

  /// No description provided for @tutBonusSpeedSub.
  ///
  /// In en_GB, this message translates to:
  /// **'+20% in classic'**
  String get tutBonusSpeedSub;

  /// No description provided for @tutRankGlobal.
  ///
  /// In en_GB, this message translates to:
  /// **'Global ranking\nby language'**
  String get tutRankGlobal;

  /// No description provided for @tutRankDaily.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily challenge\nranking'**
  String get tutRankDaily;

  /// No description provided for @tutSeasonInfo.
  ///
  /// In en_GB, this message translates to:
  /// **'Each season lasts 3 months. The best players get exclusive badges (see them in Achievements).'**
  String get tutSeasonInfo;

  /// No description provided for @seasonEndsToday.
  ///
  /// In en_GB, this message translates to:
  /// **'The season ends today!'**
  String get seasonEndsToday;

  /// No description provided for @seasonEndsOneDay.
  ///
  /// In en_GB, this message translates to:
  /// **'1 day left in the season!'**
  String get seasonEndsOneDay;

  /// No description provided for @seasonEndsDays.
  ///
  /// In en_GB, this message translates to:
  /// **'{days} days left in the season'**
  String get seasonEndsDays;

  /// No description provided for @seasonScoreNow.
  ///
  /// In en_GB, this message translates to:
  /// **'Score now to lock in your league!'**
  String get seasonScoreNow;

  /// No description provided for @mpWhatToDo.
  ///
  /// In en_GB, this message translates to:
  /// **'What do you want to do?'**
  String get mpWhatToDo;

  /// No description provided for @mpCreateRoomSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Start a new game'**
  String get mpCreateRoomSubtitle;

  /// No description provided for @mpJoinRoomSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Scan QR or enter a code'**
  String get mpJoinRoomSubtitle;

  /// No description provided for @scanQRHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Center the QR code in the frame'**
  String get scanQRHint;

  /// No description provided for @codeMustBe6.
  ///
  /// In en_GB, this message translates to:
  /// **'The code must be 6 characters'**
  String get codeMustBe6;

  /// No description provided for @roomExpiredError.
  ///
  /// In en_GB, this message translates to:
  /// **'This room has expired (over 24h inactive). Ask for a new code.'**
  String get roomExpiredError;

  /// No description provided for @roomNotFoundError.
  ///
  /// In en_GB, this message translates to:
  /// **'Room not found. Check the code.'**
  String get roomNotFoundError;

  /// No description provided for @roomInProgressError.
  ///
  /// In en_GB, this message translates to:
  /// **'This game has already started. You can\'t join.'**
  String get roomInProgressError;

  /// No description provided for @differentLanguageTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Different language'**
  String get differentLanguageTitle;

  /// No description provided for @differentLanguageBody.
  ///
  /// In en_GB, this message translates to:
  /// **'This room plays in \"{room}\" but your language is set to \"{mine}\".\n\nThe game will be played in the room\'s language. Do you want to join?'**
  String get differentLanguageBody;

  /// No description provided for @gamesTodayCount.
  ///
  /// In en_GB, this message translates to:
  /// **'Games today: {used}/{limit}'**
  String get gamesTodayCount;

  /// No description provided for @dailyLimitReached.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily limit reached'**
  String get dailyLimitReached;

  /// No description provided for @dailyLimitBody.
  ///
  /// In en_GB, this message translates to:
  /// **'Free users can create {limit} multiplayer games per day.'**
  String get dailyLimitBody;

  /// No description provided for @dailyLimitHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Your limit resets tomorrow, or go PREMIUM for unlimited games.'**
  String get dailyLimitHint;

  /// No description provided for @tomorrow.
  ///
  /// In en_GB, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @seePremium.
  ///
  /// In en_GB, this message translates to:
  /// **'See PREMIUM'**
  String get seePremium;

  /// No description provided for @leaveGameQuestion.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave the game?'**
  String get leaveGameQuestion;

  /// No description provided for @leaveGameWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'If you leave now you\'ll abandon the game and the results of the rounds played won\'t be saved.'**
  String get leaveGameWarning;

  /// No description provided for @leave.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In en_GB, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @errorStartingNextRound.
  ///
  /// In en_GB, this message translates to:
  /// **'Error starting next round'**
  String get errorStartingNextRound;

  /// No description provided for @endGameQuestion.
  ///
  /// In en_GB, this message translates to:
  /// **'End the game?'**
  String get endGameQuestion;

  /// No description provided for @endGamePartialWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'The final results will show the rounds played so far.'**
  String get endGamePartialWarning;

  /// No description provided for @roundFinished.
  ///
  /// In en_GB, this message translates to:
  /// **'Round {round} finished'**
  String get roundFinished;

  /// No description provided for @decideWhenContinue.
  ///
  /// In en_GB, this message translates to:
  /// **'Decide when to continue'**
  String get decideWhenContinue;

  /// No description provided for @waitingForHost.
  ///
  /// In en_GB, this message translates to:
  /// **'Waiting for the host...'**
  String get waitingForHost;

  /// No description provided for @roundScore.
  ///
  /// In en_GB, this message translates to:
  /// **'Round {round} score'**
  String get roundScore;

  /// No description provided for @calculatingScores.
  ///
  /// In en_GB, this message translates to:
  /// **'Calculating scores...'**
  String get calculatingScores;

  /// No description provided for @wordsCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} words'**
  String get wordsCount;

  /// No description provided for @totalPts.
  ///
  /// In en_GB, this message translates to:
  /// **'total pts'**
  String get totalPts;

  /// No description provided for @thisRoundPts.
  ///
  /// In en_GB, this message translates to:
  /// **'+{score} this round'**
  String get thisRoundPts;

  /// No description provided for @roundXofY.
  ///
  /// In en_GB, this message translates to:
  /// **'Round {current} of {total}'**
  String get roundXofY;

  /// No description provided for @lastRoundCompleted.
  ///
  /// In en_GB, this message translates to:
  /// **'Last round completed'**
  String get lastRoundCompleted;

  /// No description provided for @startRoundX.
  ///
  /// In en_GB, this message translates to:
  /// **'Start Round {round}'**
  String get startRoundX;

  /// No description provided for @endGameButton.
  ///
  /// In en_GB, this message translates to:
  /// **'End Game'**
  String get endGameButton;

  /// No description provided for @hostDisconnected.
  ///
  /// In en_GB, this message translates to:
  /// **'The host seems disconnected'**
  String get hostDisconnected;

  /// No description provided for @viewPartialResults.
  ///
  /// In en_GB, this message translates to:
  /// **'View partial results'**
  String get viewPartialResults;

  /// No description provided for @leaveGameButton.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave the game'**
  String get leaveGameButton;

  /// No description provided for @you.
  ///
  /// In en_GB, this message translates to:
  /// **'YOU'**
  String get you;

  /// No description provided for @victory.
  ///
  /// In en_GB, this message translates to:
  /// **'VICTORY!'**
  String get victory;

  /// No description provided for @gameFinished.
  ///
  /// In en_GB, this message translates to:
  /// **'GAME OVER'**
  String get gameFinished;

  /// No description provided for @congratsYouWon.
  ///
  /// In en_GB, this message translates to:
  /// **'Congratulations, you won!'**
  String get congratsYouWon;

  /// No description provided for @winnerName.
  ///
  /// In en_GB, this message translates to:
  /// **'Winner: {name}'**
  String get winnerName;

  /// No description provided for @tiebreakWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Points tie broken by fewer words (longer words)'**
  String get tiebreakWords;

  /// No description provided for @tiebreakLongest.
  ///
  /// In en_GB, this message translates to:
  /// **'Points and words tie broken by longest word ({letters} letters)'**
  String get tiebreakLongest;

  /// No description provided for @tiebreakTotal.
  ///
  /// In en_GB, this message translates to:
  /// **'Full tie — first to join the room wins'**
  String get tiebreakTotal;

  /// No description provided for @fullRanking.
  ///
  /// In en_GB, this message translates to:
  /// **'Full Ranking'**
  String get fullRanking;

  /// No description provided for @yourStats.
  ///
  /// In en_GB, this message translates to:
  /// **'Your Stats'**
  String get yourStats;

  /// No description provided for @bestWord.
  ///
  /// In en_GB, this message translates to:
  /// **'Best word'**
  String get bestWord;

  /// No description provided for @backToHome.
  ///
  /// In en_GB, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @newGame.
  ///
  /// In en_GB, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @shareMultiTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA Multiplayer'**
  String get shareMultiTitle;

  /// No description provided for @shareMultiWon.
  ///
  /// In en_GB, this message translates to:
  /// **'I won the game!'**
  String get shareMultiWon;

  /// No description provided for @shareMultiPlayed.
  ///
  /// In en_GB, this message translates to:
  /// **'What a game!'**
  String get shareMultiPlayed;

  /// No description provided for @shareMultiStats.
  ///
  /// In en_GB, this message translates to:
  /// **'{words} words · {score} points'**
  String get shareMultiStats;

  /// No description provided for @shareMultiCta.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge your friends on LETRIXA!'**
  String get shareMultiCta;

  /// No description provided for @shareMultiSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'My result on LETRIXA'**
  String get shareMultiSubject;

  /// No description provided for @noActiveRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'No active room'**
  String get noActiveRoom;

  /// No description provided for @errorValidatingRoom.
  ///
  /// In en_GB, this message translates to:
  /// **'Error validating room'**
  String get errorValidatingRoom;

  /// No description provided for @roomExpiredTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Room Expired'**
  String get roomExpiredTitle;

  /// No description provided for @roomExpiredBody.
  ///
  /// In en_GB, this message translates to:
  /// **'This room has expired due to inactivity (over 24 hours). Please create a new room.'**
  String get roomExpiredBody;

  /// No description provided for @understood.
  ///
  /// In en_GB, this message translates to:
  /// **'Got it'**
  String get understood;

  /// No description provided for @errorLoadingGame.
  ///
  /// In en_GB, this message translates to:
  /// **'Error loading the game'**
  String get errorLoadingGame;

  /// No description provided for @onlyHostCanStart.
  ///
  /// In en_GB, this message translates to:
  /// **'Only the host can start the game'**
  String get onlyHostCanStart;

  /// No description provided for @needTwoPlayers.
  ///
  /// In en_GB, this message translates to:
  /// **'At least 2 players are needed'**
  String get needTwoPlayers;

  /// No description provided for @errorStartingGame.
  ///
  /// In en_GB, this message translates to:
  /// **'Error starting the game'**
  String get errorStartingGame;

  /// No description provided for @leaveRoomQuestion.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave the room?'**
  String get leaveRoomQuestion;

  /// No description provided for @leaveRoomWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'If you leave now, you\'ll be removed from the game.'**
  String get leaveRoomWarning;

  /// No description provided for @waitingRoomTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Waiting Room'**
  String get waitingRoomTitle;

  /// No description provided for @reconnecting.
  ///
  /// In en_GB, this message translates to:
  /// **'Reconnecting...'**
  String get reconnecting;

  /// No description provided for @boardSizeLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Board: {size}x{size}'**
  String get boardSizeLabel;

  /// No description provided for @playersTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Players'**
  String get playersTitle;

  /// No description provided for @startGameCount.
  ///
  /// In en_GB, this message translates to:
  /// **'Start Game ({count})'**
  String get startGameCount;

  /// No description provided for @nextChallengeInHM.
  ///
  /// In en_GB, this message translates to:
  /// **'Next challenge in {h}h {m}min'**
  String get nextChallengeInHM;

  /// No description provided for @nextChallengeInM.
  ///
  /// In en_GB, this message translates to:
  /// **'Next challenge in {m}min'**
  String get nextChallengeInM;

  /// No description provided for @copy.
  ///
  /// In en_GB, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @clShareSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA League'**
  String get clShareSubject;

  /// No description provided for @clShareBody.
  ///
  /// In en_GB, this message translates to:
  /// **'Join my league \"{name}\" in LETRIXA with the code: {code}\n\nAvailable on Google Play.'**
  String get clShareBody;

  /// No description provided for @clCodeCopied.
  ///
  /// In en_GB, this message translates to:
  /// **'Code {code} copied'**
  String get clCodeCopied;

  /// No description provided for @clLeaveTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave the league?'**
  String get clLeaveTitle;

  /// No description provided for @clLeaveMessage.
  ///
  /// In en_GB, this message translates to:
  /// **'You\'ll lose your progress in this league. You can rejoin if you have the code.'**
  String get clLeaveMessage;

  /// No description provided for @clLeaveError.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t leave'**
  String get clLeaveError;

  /// No description provided for @clLeaveTooltip.
  ///
  /// In en_GB, this message translates to:
  /// **'Leave league'**
  String get clLeaveTooltip;

  /// No description provided for @clFinished.
  ///
  /// In en_GB, this message translates to:
  /// **'Finished'**
  String get clFinished;

  /// No description provided for @clEndsToday.
  ///
  /// In en_GB, this message translates to:
  /// **'Ends today'**
  String get clEndsToday;

  /// No description provided for @clDaysLeft.
  ///
  /// In en_GB, this message translates to:
  /// **'{days} days left'**
  String get clDaysLeft;

  /// No description provided for @clClosed.
  ///
  /// In en_GB, this message translates to:
  /// **'League closed'**
  String get clClosed;

  /// No description provided for @clPlayersCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count}/{max} players'**
  String get clPlayersCount;

  /// No description provided for @clCodeLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Code: {code}'**
  String get clCodeLabel;

  /// No description provided for @clNoMembers.
  ///
  /// In en_GB, this message translates to:
  /// **'No members with a score yet.\nPlay a multiplayer game to get started.'**
  String get clNoMembers;

  /// No description provided for @clLeaderboard.
  ///
  /// In en_GB, this message translates to:
  /// **'Leaderboard'**
  String get clLeaderboard;

  /// No description provided for @clCustomLeagueTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Custom league'**
  String get clCustomLeagueTitle;

  /// No description provided for @clCustomLeagueDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Create a private league and share it with your friends. Only premium accounts can create them; anyone can join with the invite code.'**
  String get clCustomLeagueDesc;

  /// No description provided for @clCreateLeague.
  ///
  /// In en_GB, this message translates to:
  /// **'Create league'**
  String get clCreateLeague;

  /// No description provided for @clCreateLeaguePremiumOnly.
  ///
  /// In en_GB, this message translates to:
  /// **'Create league (premium only)'**
  String get clCreateLeaguePremiumOnly;

  /// No description provided for @clJoinWithCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Join with code'**
  String get clJoinWithCode;

  /// No description provided for @clMyLeagues.
  ///
  /// In en_GB, this message translates to:
  /// **'My leagues'**
  String get clMyLeagues;

  /// No description provided for @clGoPremium.
  ///
  /// In en_GB, this message translates to:
  /// **'Go premium'**
  String get clGoPremium;

  /// No description provided for @clPendingClose.
  ///
  /// In en_GB, this message translates to:
  /// **'Pending closure'**
  String get clPendingClose;

  /// No description provided for @clLeagueNameLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'League name'**
  String get clLeagueNameLabel;

  /// No description provided for @clLeagueNameHint.
  ///
  /// In en_GB, this message translates to:
  /// **'e.g. Family 2026'**
  String get clLeagueNameHint;

  /// No description provided for @clDurationLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Duration:'**
  String get clDurationLabel;

  /// No description provided for @clDaysShort.
  ///
  /// In en_GB, this message translates to:
  /// **'{days} days'**
  String get clDaysShort;

  /// No description provided for @clCreateError.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t create'**
  String get clCreateError;

  /// No description provided for @clCreate.
  ///
  /// In en_GB, this message translates to:
  /// **'Create'**
  String get clCreate;

  /// No description provided for @clLeagueCreated.
  ///
  /// In en_GB, this message translates to:
  /// **'League created!'**
  String get clLeagueCreated;

  /// No description provided for @clInviteCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Invite code'**
  String get clInviteCode;

  /// No description provided for @clShareWithFriends.
  ///
  /// In en_GB, this message translates to:
  /// **'Share it with your friends so they can join.'**
  String get clShareWithFriends;

  /// No description provided for @clViewLeague.
  ///
  /// In en_GB, this message translates to:
  /// **'View league'**
  String get clViewLeague;

  /// No description provided for @clJoinLeagueTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Join a league'**
  String get clJoinLeagueTitle;

  /// No description provided for @clCodeHint.
  ///
  /// In en_GB, this message translates to:
  /// **'e.g. AB12CD'**
  String get clCodeHint;

  /// No description provided for @clJoined.
  ///
  /// In en_GB, this message translates to:
  /// **'You joined \"{name}\"'**
  String get clJoined;

  /// No description provided for @clJoinError.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t join'**
  String get clJoinError;

  /// No description provided for @clJoin.
  ///
  /// In en_GB, this message translates to:
  /// **'Join'**
  String get clJoin;

  /// No description provided for @clClosing.
  ///
  /// In en_GB, this message translates to:
  /// **'Closing...'**
  String get clClosing;

  /// No description provided for @testNotification.
  ///
  /// In en_GB, this message translates to:
  /// **'Test notification'**
  String get testNotification;

  /// No description provided for @testNotificationSent.
  ///
  /// In en_GB, this message translates to:
  /// **'Test notification sent'**
  String get testNotificationSent;

  /// No description provided for @notifPermissionDenied.
  ///
  /// In en_GB, this message translates to:
  /// **'Notification permission denied. Enable it in your system settings.'**
  String get notifPermissionDenied;

  /// No description provided for @appearance.
  ///
  /// In en_GB, this message translates to:
  /// **'APPEARANCE'**
  String get appearance;

  /// No description provided for @themeLight.
  ///
  /// In en_GB, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en_GB, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In en_GB, this message translates to:
  /// **'Follow system'**
  String get themeSystem;

  /// No description provided for @themeModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Light, dark or follow the system'**
  String get themeModeDesc;

  /// No description provided for @linkAccountSave.
  ///
  /// In en_GB, this message translates to:
  /// **'Link account (save data)'**
  String get linkAccountSave;

  /// No description provided for @activatePremiumPrice.
  ///
  /// In en_GB, this message translates to:
  /// **'Activate Premium · €4.99'**
  String get activatePremiumPrice;

  /// No description provided for @reminderSetAt.
  ///
  /// In en_GB, this message translates to:
  /// **'Reminder set for {time}'**
  String get reminderSetAt;

  /// No description provided for @promoCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Promo code'**
  String get promoCode;

  /// No description provided for @enterYourCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter your code'**
  String get enterYourCode;

  /// No description provided for @codeIncorrect.
  ///
  /// In en_GB, this message translates to:
  /// **'Incorrect code'**
  String get codeIncorrect;

  /// No description provided for @upLinking.
  ///
  /// In en_GB, this message translates to:
  /// **'Linking your account...'**
  String get upLinking;

  /// No description provided for @upUploadingScore.
  ///
  /// In en_GB, this message translates to:
  /// **'Uploading score...'**
  String get upUploadingScore;

  /// No description provided for @upUploadingStats.
  ///
  /// In en_GB, this message translates to:
  /// **'Uploading stats...'**
  String get upUploadingStats;

  /// No description provided for @upUploadingAchievements.
  ///
  /// In en_GB, this message translates to:
  /// **'Uploading achievements...'**
  String get upUploadingAchievements;

  /// No description provided for @upPremiumActivated.
  ///
  /// In en_GB, this message translates to:
  /// **'Premium account activated!'**
  String get upPremiumActivated;

  /// No description provided for @upErrAlreadyLinked.
  ///
  /// In en_GB, this message translates to:
  /// **'This account is already linked to another player.'**
  String get upErrAlreadyLinked;

  /// No description provided for @upErrDeviceVerify.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t verify your device. Please try again.'**
  String get upErrDeviceVerify;

  /// No description provided for @upErrNoProfile.
  ///
  /// In en_GB, this message translates to:
  /// **'Local profile not found. Did you finish registration?'**
  String get upErrNoProfile;

  /// No description provided for @upErrGeneric.
  ///
  /// In en_GB, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get upErrGeneric;

  /// No description provided for @upErrInvalidEmail.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter a valid email.'**
  String get upErrInvalidEmail;

  /// No description provided for @upErrSendCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t send the code. Check the email.'**
  String get upErrSendCode;

  /// No description provided for @upErrCodeLength.
  ///
  /// In en_GB, this message translates to:
  /// **'The code has 6 digits.'**
  String get upErrCodeLength;

  /// No description provided for @upErrWrongCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Incorrect or expired code. Please try again.'**
  String get upErrWrongCode;

  /// No description provided for @upActivatePremium.
  ///
  /// In en_GB, this message translates to:
  /// **'Activate Premium'**
  String get upActivatePremium;

  /// No description provided for @upRetry.
  ///
  /// In en_GB, this message translates to:
  /// **'Try again'**
  String get upRetry;

  /// No description provided for @upGoPremiumTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Go Premium!'**
  String get upGoPremiumTitle;

  /// No description provided for @upGoPremiumSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Link an account to save your progress and access it from any device.'**
  String get upGoPremiumSubtitle;

  /// No description provided for @upBenefitCloud.
  ///
  /// In en_GB, this message translates to:
  /// **'Your progress safe in the cloud'**
  String get upBenefitCloud;

  /// No description provided for @upBenefitAnyDevice.
  ///
  /// In en_GB, this message translates to:
  /// **'Access from any device'**
  String get upBenefitAnyDevice;

  /// No description provided for @upBenefitRanking.
  ///
  /// In en_GB, this message translates to:
  /// **'Private leagues with your friends'**
  String get upBenefitRanking;

  /// No description provided for @upBenefitNoAds.
  ///
  /// In en_GB, this message translates to:
  /// **'No ads'**
  String get upBenefitNoAds;

  /// No description provided for @upContinueGoogle.
  ///
  /// In en_GB, this message translates to:
  /// **'Continue with Google'**
  String get upContinueGoogle;

  /// No description provided for @upContinueEmail.
  ///
  /// In en_GB, this message translates to:
  /// **'Continue with Email'**
  String get upContinueEmail;

  /// No description provided for @upPriceLine.
  ///
  /// In en_GB, this message translates to:
  /// **'One-time payment · €4.99 · Valid for 5 years'**
  String get upPriceLine;

  /// No description provided for @upNeedHelp.
  ///
  /// In en_GB, this message translates to:
  /// **'Need help?'**
  String get upNeedHelp;

  /// No description provided for @upEmailCopied.
  ///
  /// In en_GB, this message translates to:
  /// **'Email copied to clipboard'**
  String get upEmailCopied;

  /// No description provided for @upEnterEmailTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter your email'**
  String get upEnterEmailTitle;

  /// No description provided for @upEnterEmailDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We\'ll send you a 6-digit code to verify your identity.'**
  String get upEnterEmailDesc;

  /// No description provided for @upEmailHint.
  ///
  /// In en_GB, this message translates to:
  /// **'you@email.com'**
  String get upEmailHint;

  /// No description provided for @upSendCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Send code'**
  String get upSendCode;

  /// No description provided for @upEnterCodeTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter the code'**
  String get upEnterCodeTitle;

  /// No description provided for @upCodeSentTo.
  ///
  /// In en_GB, this message translates to:
  /// **'We\'ve sent a 6-digit code to {email}'**
  String get upCodeSentTo;

  /// No description provided for @upVerifyCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Verify code'**
  String get upVerifyCode;

  /// No description provided for @upResendChangeEmail.
  ///
  /// In en_GB, this message translates to:
  /// **'Resend or change email'**
  String get upResendChangeEmail;

  /// No description provided for @aboutTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en_GB, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @aboutTagline.
  ///
  /// In en_GB, this message translates to:
  /// **'The ultimate word game'**
  String get aboutTagline;

  /// No description provided for @aboutSectionTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'About LETRIXA'**
  String get aboutSectionTitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA is a word game designed to exercise your mind while having fun. Find words, compete with friends and challenge yourself in the daily challenge.'**
  String get aboutDescription;

  /// No description provided for @aboutDeveloper.
  ///
  /// In en_GB, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutDeveloperLocation.
  ///
  /// In en_GB, this message translates to:
  /// **'Spain'**
  String get aboutDeveloperLocation;

  /// No description provided for @aboutLegal.
  ///
  /// In en_GB, this message translates to:
  /// **'Legal'**
  String get aboutLegal;

  /// No description provided for @aboutPrivacySubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'How we protect your data'**
  String get aboutPrivacySubtitle;

  /// No description provided for @aboutTermsSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'App usage rules'**
  String get aboutTermsSubtitle;

  /// No description provided for @aboutLicenses.
  ///
  /// In en_GB, this message translates to:
  /// **'Open-source licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutLicensesSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'View licenses of the libraries used'**
  String get aboutLicensesSubtitle;

  /// No description provided for @aboutShareTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Share LETRIXA'**
  String get aboutShareTitle;

  /// No description provided for @aboutSharePrompt.
  ///
  /// In en_GB, this message translates to:
  /// **'Do you like LETRIXA? Share it with your friends!'**
  String get aboutSharePrompt;

  /// No description provided for @aboutShareButton.
  ///
  /// In en_GB, this message translates to:
  /// **'Share app'**
  String get aboutShareButton;

  /// No description provided for @aboutShareMessage.
  ///
  /// In en_GB, this message translates to:
  /// **'Try LETRIXA! 🎯 An addictive and fun word game. Download it now!'**
  String get aboutShareMessage;

  /// No description provided for @aboutShareSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'I recommend LETRIXA'**
  String get aboutShareSubject;

  /// No description provided for @aboutRightsReserved.
  ///
  /// In en_GB, this message translates to:
  /// **'All rights reserved.'**
  String get aboutRightsReserved;

  /// No description provided for @aboutMadeWith.
  ///
  /// In en_GB, this message translates to:
  /// **'Made with ❤️ in Spain'**
  String get aboutMadeWith;

  /// No description provided for @host.
  ///
  /// In en_GB, this message translates to:
  /// **'Host'**
  String get host;

  /// No description provided for @activate.
  ///
  /// In en_GB, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @loadingGeneratingBoard.
  ///
  /// In en_GB, this message translates to:
  /// **'Generating board...'**
  String get loadingGeneratingBoard;

  /// No description provided for @loadingAnalyzingWords.
  ///
  /// In en_GB, this message translates to:
  /// **'Analyzing words...'**
  String get loadingAnalyzingWords;

  /// No description provided for @loadingAlmostReady.
  ///
  /// In en_GB, this message translates to:
  /// **'Almost ready...'**
  String get loadingAlmostReady;

  /// No description provided for @loadingCompleted.
  ///
  /// In en_GB, this message translates to:
  /// **'Done!'**
  String get loadingCompleted;

  /// No description provided for @shareAchievementSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'Achievement in LETRIXA'**
  String get shareAchievementSubject;

  /// No description provided for @shareAchievementUnlocked.
  ///
  /// In en_GB, this message translates to:
  /// **'Achievement unlocked'**
  String get shareAchievementUnlocked;

  /// No description provided for @shareGetAchievements.
  ///
  /// In en_GB, this message translates to:
  /// **'Play and earn your own achievements!'**
  String get shareGetAchievements;

  /// No description provided for @shareAchievementTooltip.
  ///
  /// In en_GB, this message translates to:
  /// **'Share achievement'**
  String get shareAchievementTooltip;

  /// No description provided for @shareResultSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'My LETRIXA result'**
  String get shareResultSubject;

  /// No description provided for @shareBeatScore.
  ///
  /// In en_GB, this message translates to:
  /// **'Download LETRIXA and beat my score!'**
  String get shareBeatScore;

  /// No description provided for @countdownSound.
  ///
  /// In en_GB, this message translates to:
  /// **'Countdown sound'**
  String get countdownSound;

  /// No description provided for @mmHubTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Real-time 1v1'**
  String get mmHubTitle;

  /// No description provided for @mmHubDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We match you with someone at your level. Your ELO goes up or down.'**
  String get mmHubDesc;

  /// No description provided for @mmSearching.
  ///
  /// In en_GB, this message translates to:
  /// **'Finding an opponent…'**
  String get mmSearching;

  /// No description provided for @mmSearchingHint.
  ///
  /// In en_GB, this message translates to:
  /// **'We prioritise players at your level'**
  String get mmSearchingHint;

  /// No description provided for @mmError.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t find an opponent. Please try again.'**
  String get mmError;

  /// No description provided for @rateApp.
  ///
  /// In en_GB, this message translates to:
  /// **'Rate the app'**
  String get rateApp;

  /// No description provided for @rateAppDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Tell us what you think on Google Play'**
  String get rateAppDesc;

  /// No description provided for @rateAppOpeningStore.
  ///
  /// In en_GB, this message translates to:
  /// **'Opening Google Play...'**
  String get rateAppOpeningStore;

  /// No description provided for @reactions.
  ///
  /// In en_GB, this message translates to:
  /// **'Reactions'**
  String get reactions;

  /// No description provided for @reactionHello.
  ///
  /// In en_GB, this message translates to:
  /// **'Hi there!'**
  String get reactionHello;

  /// No description provided for @reactionFire.
  ///
  /// In en_GB, this message translates to:
  /// **'On fire!'**
  String get reactionFire;

  /// No description provided for @reactionClap.
  ///
  /// In en_GB, this message translates to:
  /// **'Well played!'**
  String get reactionClap;

  /// No description provided for @reactionWow.
  ///
  /// In en_GB, this message translates to:
  /// **'Amazing!'**
  String get reactionWow;

  /// No description provided for @reactionSweat.
  ///
  /// In en_GB, this message translates to:
  /// **'That was close!'**
  String get reactionSweat;

  /// No description provided for @mmConfigTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Set up the match'**
  String get mmConfigTitle;

  /// No description provided for @mmConfigSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Pick your format. We’ll match you with a player of similar skill looking for the same thing.'**
  String get mmConfigSubtitle;

  /// No description provided for @mmRounds.
  ///
  /// In en_GB, this message translates to:
  /// **'Rounds'**
  String get mmRounds;

  /// No description provided for @mmTimePerRound.
  ///
  /// In en_GB, this message translates to:
  /// **'{time} per round'**
  String get mmTimePerRound;

  /// No description provided for @mmTimeAutoHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Time depends on the board size'**
  String get mmTimeAutoHint;

  /// No description provided for @mmFindOpponent.
  ///
  /// In en_GB, this message translates to:
  /// **'Find opponent'**
  String get mmFindOpponent;

  /// No description provided for @wtNext.
  ///
  /// In en_GB, this message translates to:
  /// **'Next'**
  String get wtNext;

  /// No description provided for @wtHubDestHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap “Next” to return to the tour.'**
  String get wtHubDestHint;

  /// No description provided for @wtSkip.
  ///
  /// In en_GB, this message translates to:
  /// **'Skip'**
  String get wtSkip;

  /// No description provided for @wtTapHere.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap here to try it'**
  String get wtTapHere;

  /// No description provided for @wtTourBarHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Guided tour: take a look and continue'**
  String get wtTourBarHint;

  /// No description provided for @wtStep1Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Play your first game'**
  String get wtStep1Title;

  /// No description provided for @wtStep1Body.
  ///
  /// In en_GB, this message translates to:
  /// **'Start solo: build words by linking neighbouring letters on the board. No rush, no rival.'**
  String get wtStep1Body;

  /// No description provided for @wtStep2Title.
  ///
  /// In en_GB, this message translates to:
  /// **'The daily challenge'**
  String get wtStep2Title;

  /// No description provided for @wtStep2Body.
  ///
  /// In en_GB, this message translates to:
  /// **'One new word every day, the same for everyone. Play daily to keep your streak alive.'**
  String get wtStep2Body;

  /// No description provided for @wtStep3Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Take on a bot'**
  String get wtStep3Title;

  /// No description provided for @wtStep3Body.
  ///
  /// In en_GB, this message translates to:
  /// **'Pick a bot and beat it. It’s the best place to practise before facing real people.'**
  String get wtStep3Body;

  /// No description provided for @wtStep4Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Play against real people'**
  String get wtStep4Title;

  /// No description provided for @wtStep4Body.
  ///
  /// In en_GB, this message translates to:
  /// **'This is multiplayer: ELO matchmaking against strangers, private rooms with friends by code or QR, async duels, and your friends list.'**
  String get wtStep4Body;

  /// No description provided for @wtStep5Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Your achievements'**
  String get wtStep5Title;

  /// No description provided for @wtStep5Body.
  ///
  /// In en_GB, this message translates to:
  /// **'This is where you unlock achievements and level up as you play.'**
  String get wtStep5Body;

  /// No description provided for @wtDoneTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Tour complete!'**
  String get wtDoneTitle;

  /// No description provided for @wtDoneBody.
  ///
  /// In en_GB, this message translates to:
  /// **'You know LETRIXA now. Your turn: play, climb the ELO ranks and unlock achievements.'**
  String get wtDoneBody;

  /// No description provided for @wtDoneCta.
  ///
  /// In en_GB, this message translates to:
  /// **'Let’s play!'**
  String get wtDoneCta;

  /// No description provided for @tipBoardLink.
  ///
  /// In en_GB, this message translates to:
  /// **'Link neighbouring letters (diagonals count) to build words. Start by tapping a letter on the board.'**
  String get tipBoardLink;

  /// No description provided for @tipMinLetters.
  ///
  /// In en_GB, this message translates to:
  /// **'Three letters minimum. The longer the word, the more points it’s worth.'**
  String get tipMinLetters;

  /// No description provided for @tipHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Stuck? The 💡 button gives you a word that’s on the board.'**
  String get tipHint;

  /// No description provided for @tipSameBoard.
  ///
  /// In en_GB, this message translates to:
  /// **'Your rival plays the SAME board at the same time. Most points wins.'**
  String get tipSameBoard;

  /// No description provided for @tipReactions.
  ///
  /// In en_GB, this message translates to:
  /// **'Use the 😀 button to send your rival a reaction.'**
  String get tipReactions;

  /// No description provided for @tipDailySevenLetters.
  ///
  /// In en_GB, this message translates to:
  /// **'Build a 7-letter word and submit it. You get 5 tries.'**
  String get tipDailySevenLetters;

  /// No description provided for @tipDailyColors.
  ///
  /// In en_GB, this message translates to:
  /// **'After each try the letters get coloured: green = right letter, right spot · orange = in the word, wrong spot · red = not in the word.'**
  String get tipDailyColors;

  /// No description provided for @tipGotIt.
  ///
  /// In en_GB, this message translates to:
  /// **'Got it!'**
  String get tipGotIt;

  /// No description provided for @levelShort.
  ///
  /// In en_GB, this message translates to:
  /// **'Lv. '**
  String get levelShort;

  /// No description provided for @wlApprentice.
  ///
  /// In en_GB, this message translates to:
  /// **'Apprentice'**
  String get wlApprentice;

  /// No description provided for @wlExplorer.
  ///
  /// In en_GB, this message translates to:
  /// **'Explorer'**
  String get wlExplorer;

  /// No description provided for @wlVeteran.
  ///
  /// In en_GB, this message translates to:
  /// **'Veteran'**
  String get wlVeteran;

  /// No description provided for @wlScholar.
  ///
  /// In en_GB, this message translates to:
  /// **'Scholar'**
  String get wlScholar;

  /// No description provided for @wlVirtuoso.
  ///
  /// In en_GB, this message translates to:
  /// **'Virtuoso'**
  String get wlVirtuoso;

  /// No description provided for @wlChampion.
  ///
  /// In en_GB, this message translates to:
  /// **'Champion'**
  String get wlChampion;

  /// No description provided for @wlElite.
  ///
  /// In en_GB, this message translates to:
  /// **'Elite'**
  String get wlElite;

  /// No description provided for @wlSage.
  ///
  /// In en_GB, this message translates to:
  /// **'Sage'**
  String get wlSage;

  /// No description provided for @wlGrandMaster.
  ///
  /// In en_GB, this message translates to:
  /// **'Grandmaster'**
  String get wlGrandMaster;

  /// No description provided for @wlOracle.
  ///
  /// In en_GB, this message translates to:
  /// **'Oracle'**
  String get wlOracle;

  /// No description provided for @wlTitan.
  ///
  /// In en_GB, this message translates to:
  /// **'Titan'**
  String get wlTitan;

  /// No description provided for @wlMyth.
  ///
  /// In en_GB, this message translates to:
  /// **'Myth'**
  String get wlMyth;

  /// No description provided for @wlImmortal.
  ///
  /// In en_GB, this message translates to:
  /// **'Immortal'**
  String get wlImmortal;

  /// No description provided for @wlSupreme.
  ///
  /// In en_GB, this message translates to:
  /// **'Supreme'**
  String get wlSupreme;

  /// No description provided for @leagueTier7.
  ///
  /// In en_GB, this message translates to:
  /// **'Ruby'**
  String get leagueTier7;

  /// No description provided for @leagueTier8.
  ///
  /// In en_GB, this message translates to:
  /// **'Diamond'**
  String get leagueTier8;

  /// No description provided for @leagueTier9.
  ///
  /// In en_GB, this message translates to:
  /// **'Master'**
  String get leagueTier9;

  /// No description provided for @leagueTier10.
  ///
  /// In en_GB, this message translates to:
  /// **'Grandmaster'**
  String get leagueTier10;

  /// No description provided for @leagueTier11.
  ///
  /// In en_GB, this message translates to:
  /// **'Legend'**
  String get leagueTier11;

  /// No description provided for @rankingsEloHint.
  ///
  /// In en_GB, this message translates to:
  /// **'ELO only moves in multiplayer matches'**
  String get rankingsEloHint;

  /// No description provided for @friendsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Friends'**
  String get friendsTitle;

  /// No description provided for @friendsHubDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Your list, their ELO and challenges between you'**
  String get friendsHubDesc;

  /// No description provided for @friendsInvite.
  ///
  /// In en_GB, this message translates to:
  /// **'Invite friend'**
  String get friendsInvite;

  /// No description provided for @friendsShareSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'Be my friend on LETRIXA'**
  String get friendsShareSubject;

  /// No description provided for @friendsShareText.
  ///
  /// In en_GB, this message translates to:
  /// **'Add me as a friend on LETRIXA! Open this link and accept the friend request:'**
  String get friendsShareText;

  /// No description provided for @friendsInviteTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Friend request'**
  String get friendsInviteTitle;

  /// No description provided for @friendsInviteBody.
  ///
  /// In en_GB, this message translates to:
  /// **'Someone invited you to be their friend on LETRIXA. If you accept, you’ll both show up in each other’s friends list and can challenge each other.'**
  String get friendsInviteBody;

  /// No description provided for @friendsInviteAccept.
  ///
  /// In en_GB, this message translates to:
  /// **'Accept friendship'**
  String get friendsInviteAccept;

  /// No description provided for @friendsAdded.
  ///
  /// In en_GB, this message translates to:
  /// **'You’re friends with {name}!'**
  String get friendsAdded;

  /// No description provided for @friendsInviteExpired.
  ///
  /// In en_GB, this message translates to:
  /// **'This friend link is no longer valid'**
  String get friendsInviteExpired;

  /// No description provided for @friendsInviteSelf.
  ///
  /// In en_GB, this message translates to:
  /// **'That’s your own friend link'**
  String get friendsInviteSelf;

  /// No description provided for @friendsEmptyTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'No friends yet'**
  String get friendsEmptyTitle;

  /// No description provided for @friendsEmptyBody.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap \"Invite friend\" and share your link. Whoever opens it and accepts shows up here.'**
  String get friendsEmptyBody;

  /// No description provided for @friendsRankingTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Friends leaderboard'**
  String get friendsRankingTitle;

  /// No description provided for @friendsDuel.
  ///
  /// In en_GB, this message translates to:
  /// **'Challenge to a duel'**
  String get friendsDuel;

  /// No description provided for @friendsPlayNow.
  ///
  /// In en_GB, this message translates to:
  /// **'Invite to play now'**
  String get friendsPlayNow;

  /// No description provided for @friendsRemove.
  ///
  /// In en_GB, this message translates to:
  /// **'Remove friend'**
  String get friendsRemove;

  /// No description provided for @friendsRemoveTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Remove friend'**
  String get friendsRemoveTitle;

  /// No description provided for @friendsRemoveBody.
  ///
  /// In en_GB, this message translates to:
  /// **'Remove {name} from your friends? They’ll disappear from both lists.'**
  String get friendsRemoveBody;

  /// No description provided for @friendsInviteSent.
  ///
  /// In en_GB, this message translates to:
  /// **'Invitation sent to {name}'**
  String get friendsInviteSent;

  /// No description provided for @friendsGameInvite.
  ///
  /// In en_GB, this message translates to:
  /// **'{name} invites you to play a match'**
  String get friendsGameInvite;

  /// No description provided for @friendsError.
  ///
  /// In en_GB, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get friendsError;

  /// No description provided for @accept.
  ///
  /// In en_GB, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en_GB, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @wtStep6Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Your profile'**
  String get wtStep6Title;

  /// No description provided for @wtStep6Body.
  ///
  /// In en_GB, this message translates to:
  /// **'Your stats, your ELO and your progress. That’s it, you’re all set!'**
  String get wtStep6Body;

  /// No description provided for @tipDailySubmit.
  ///
  /// In en_GB, this message translates to:
  /// **'That’s 7 letters! Now hit SUBMIT to try the word.'**
  String get tipDailySubmit;

  /// No description provided for @tipProfileLevel.
  ///
  /// In en_GB, this message translates to:
  /// **'Your level grows with the words you find (19 levels, up to 30,000 words).'**
  String get tipProfileLevel;

  /// No description provided for @tipProfileLanguage.
  ///
  /// In en_GB, this message translates to:
  /// **'This changes your game language: dictionary, daily challenge and ranking.'**
  String get tipProfileLanguage;

  /// No description provided for @tipProfileStats.
  ///
  /// In en_GB, this message translates to:
  /// **'Your stats: games, words, streaks and how you do in each mode.'**
  String get tipProfileStats;

  /// No description provided for @tipProfileSettings.
  ///
  /// In en_GB, this message translates to:
  /// **'Settings: sounds, daily-challenge reminders, light/dark theme and rating the app.'**
  String get tipProfileSettings;

  /// No description provided for @tipProfileShare.
  ///
  /// In en_GB, this message translates to:
  /// **'And this shares your profile with whoever you like.'**
  String get tipProfileShare;

  /// No description provided for @mmIntroFound.
  ///
  /// In en_GB, this message translates to:
  /// **'OPPONENT FOUND'**
  String get mmIntroFound;

  /// No description provided for @mmIntroYou.
  ///
  /// In en_GB, this message translates to:
  /// **'You'**
  String get mmIntroYou;

  /// No description provided for @mmIntroStartsIn.
  ///
  /// In en_GB, this message translates to:
  /// **'The game starts in'**
  String get mmIntroStartsIn;

  /// No description provided for @mmOfferTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Nobody in your format'**
  String get mmOfferTitle;

  /// No description provided for @mmOfferBody.
  ///
  /// In en_GB, this message translates to:
  /// **'{name} (ELO {elo}) has been waiting a while, but asked for a different game. Want to play their format?'**
  String get mmOfferBody;

  /// No description provided for @mmOfferFormat.
  ///
  /// In en_GB, this message translates to:
  /// **'{board} · {rounds} rounds · {time} per round'**
  String get mmOfferFormat;

  /// No description provided for @mmOfferAccept.
  ///
  /// In en_GB, this message translates to:
  /// **'Play'**
  String get mmOfferAccept;

  /// No description provided for @mmOfferDecline.
  ///
  /// In en_GB, this message translates to:
  /// **'Keep searching'**
  String get mmOfferDecline;

  /// No description provided for @deleteAccount.
  ///
  /// In en_GB, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Delete your account and all your data'**
  String get deleteAccountDesc;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en_GB, this message translates to:
  /// **'This action is irreversible. Your profile, stats, matches, friends, leagues and all your progress will be permanently deleted. This cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Delete'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountNotAuthorized.
  ///
  /// In en_GB, this message translates to:
  /// **'We couldn\'t verify your account on this device.'**
  String get deleteAccountNotAuthorized;

  /// No description provided for @deleteAccountError.
  ///
  /// In en_GB, this message translates to:
  /// **'Couldn\'t delete the account. Please try again.'**
  String get deleteAccountError;

  /// No description provided for @noAdsPromoTag.
  ///
  /// In en_GB, this message translates to:
  /// **'NEW'**
  String get noAdsPromoTag;

  /// No description provided for @noAdsPromoTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Goodbye, ads!'**
  String get noAdsPromoTitle;

  /// No description provided for @noAdsPromoSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA no longer has ads. No banners, no pop-ups: just you and the letters.'**
  String get noAdsPromoSubtitle;

  /// No description provided for @noAdsPromoPremiumTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'And that\'s not all… you\'re now PREMIUM!'**
  String get noAdsPromoPremiumTitle;

  /// No description provided for @noAdsPromoPremiumDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Until 31 December every player gets Premium completely free. No payment and no sign-up.'**
  String get noAdsPromoPremiumDesc;

  /// No description provided for @noAdsPromoDaysLeft.
  ///
  /// In en_GB, this message translates to:
  /// **'{n} days left'**
  String get noAdsPromoDaysLeft;

  /// No description provided for @noAdsPromoLastDay.
  ///
  /// In en_GB, this message translates to:
  /// **'Last day!'**
  String get noAdsPromoLastDay;

  /// No description provided for @noAdsPromoPerkLeagues.
  ///
  /// In en_GB, this message translates to:
  /// **'Private leagues'**
  String get noAdsPromoPerkLeagues;

  /// No description provided for @noAdsPromoPerkRooms.
  ///
  /// In en_GB, this message translates to:
  /// **'Rooms of 10'**
  String get noAdsPromoPerkRooms;

  /// No description provided for @noAdsPromoPerkName.
  ///
  /// In en_GB, this message translates to:
  /// **'Pick your name'**
  String get noAdsPromoPerkName;

  /// No description provided for @noAdsPromoPerkUnlimited.
  ///
  /// In en_GB, this message translates to:
  /// **'Unlimited games'**
  String get noAdsPromoPerkUnlimited;

  /// No description provided for @noAdsPromoPerkBots.
  ///
  /// In en_GB, this message translates to:
  /// **'Exclusive bots'**
  String get noAdsPromoPerkBots;

  /// No description provided for @noAdsPromoPerkCloud.
  ///
  /// In en_GB, this message translates to:
  /// **'Cloud backup'**
  String get noAdsPromoPerkCloud;

  /// No description provided for @noAdsPromoShare.
  ///
  /// In en_GB, this message translates to:
  /// **'Share with friends'**
  String get noAdsPromoShare;

  /// No description provided for @noAdsPromoPlay.
  ///
  /// In en_GB, this message translates to:
  /// **'Let\'s play!'**
  String get noAdsPromoPlay;

  /// No description provided for @noAdsPromoShareMessage.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA has dropped ads and until 31 December everyone gets Premium for free! Private leagues, rooms of 10, exclusive bots… Download it and play with me:'**
  String get noAdsPromoShareMessage;

  /// No description provided for @noAdsPromoShareSubject.
  ///
  /// In en_GB, this message translates to:
  /// **'LETRIXA: no ads and free Premium'**
  String get noAdsPromoShareSubject;

  /// No description provided for @premPromoBadge.
  ///
  /// In en_GB, this message translates to:
  /// **'Free Premium until 31 December'**
  String get premPromoBadge;

  /// No description provided for @premPromoKeepTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Want to stay Premium afterwards?'**
  String get premPromoKeepTitle;

  /// No description provided for @premPromoKeepDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Until 31 December you already have everything for free. To keep the perks afterwards, you can go Premium with a one-time payment.'**
  String get premPromoKeepDesc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
