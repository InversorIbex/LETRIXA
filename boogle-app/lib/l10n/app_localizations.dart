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
  /// **'Your statistics, achievements and preferences are stored only on your phone.'**
  String get dataOnDeviceDesc;

  /// No description provided for @multiplayerMode.
  ///
  /// In en_GB, this message translates to:
  /// **'Multiplayer mode'**
  String get multiplayerMode;

  /// No description provided for @multiplayerModeDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We only temporarily store game data (deleted after 24h).'**
  String get multiplayerModeDesc;

  /// No description provided for @noAds.
  ///
  /// In en_GB, this message translates to:
  /// **'No advertising'**
  String get noAds;

  /// No description provided for @noAdsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'We don\'t share, sell or use your data for adverts.'**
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
  /// **'Enter the code'**
  String get enterCode;

  /// No description provided for @askCodeFromHost.
  ///
  /// In en_GB, this message translates to:
  /// **'Ask for the code from whoever created the room'**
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
  /// **'Not correct (5/5 attempts)'**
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
  /// **'🎉 Time\'s Up! 🎉'**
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
  /// **'Room expires in 24h if not used'**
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
  /// **'Form words by connecting adjacent letters on the board. The longer the word, the more points you earn!'**
  String get objectiveDescription;

  /// No description provided for @howToSelect.
  ///
  /// In en_GB, this message translates to:
  /// **'How to Select'**
  String get howToSelect;

  /// No description provided for @howToSelectDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'Tap or drag through adjacent letters (horizontal, vertical, or diagonal). You can\'t use the same letter twice in one word.'**
  String get howToSelectDescription;

  /// No description provided for @wordRules.
  ///
  /// In en_GB, this message translates to:
  /// **'Word Rules'**
  String get wordRules;

  /// No description provided for @wordRulesDescription.
  ///
  /// In en_GB, this message translates to:
  /// **'• Minimum 3 letters\n• Must be a valid word in the dictionary\n• Letters must be adjacent\n• Can\'t repeat the same letter in one word'**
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
  /// **'• Look for common prefixes and suffixes\n• Try starting with vowels\n• Don\'t forget about diagonal connections\n• Longer words score more points'**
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
  /// **'Get started!'**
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
  /// **'Tap or drag your finger over letters to form words. Letters must be next to each other (horizontal, vertical or diagonal).'**
  String get tutorialStep2Desc;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Validate your words'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep3Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Valid words light up in green. Invalid ones in red. Remember that words must have at least 3 letters!'**
  String get tutorialStep3Desc;

  /// No description provided for @tutorialStep4Title.
  ///
  /// In en_GB, this message translates to:
  /// **'Game modes'**
  String get tutorialStep4Title;

  /// No description provided for @tutorialStep4Desc.
  ///
  /// In en_GB, this message translates to:
  /// **'Play in multiplayer mode with friends, practise solo or try the Daily Challenge: a 7-letter word every day!'**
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
