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
  /// **'Join my LETRIXA game! 🎮\n\nCode: {code}\n\nDownload LETRIXA and use this code to play with me.'**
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
  /// **'Play in multiplayer mode with friends, practise solo, or try the Daily Challenge: a 7-letter word every day!'**
  String get tutorialStep4Desc;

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

  /// No description provided for @tutorialModePractice.
  ///
  /// In en_GB, this message translates to:
  /// **'Practice'**
  String get tutorialModePractice;

  /// No description provided for @tutorialModeDailyChallenge.
  ///
  /// In en_GB, this message translates to:
  /// **'Daily Challenge'**
  String get tutorialModeDailyChallenge;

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
