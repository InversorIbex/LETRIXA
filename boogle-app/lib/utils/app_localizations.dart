// utils/app_localizations.dart - COMPLETO CON TODOS LOS GETTERS
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class AppLocalizations {
  final Locale locale;
  late Map<String, String> _localizedStrings;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    String jsonString;
    
    // Mapear locale a archivo correcto
    final localeString = locale.countryCode != null
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    
    try {
      jsonString = await rootBundle.loadString('lib/l10n/app_$localeString.json');
    } catch (e) {
      // Fallback a inglés británico
      jsonString = await rootBundle.loadString('lib/l10n/app_en_GB.json');
    }

    final Map<String, dynamic> jsonMap = json.decode(jsonString);
    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }

  // ===== GETTERS BÁSICOS =====
  String get appTitle => translate('appTitle');
  String get appSubtitle => translate('appSubtitle');
  String get findWords => translate('findWords');
  String get loading => translate('loading');
  String get loadingDictionaries => translate('loadingDictionaries');
  String get preparingEverything => translate('preparingEverything');
  String get ready => translate('ready');
  
  // ===== PRIVACIDAD Y GDPR =====
  String get privacyMatters => translate('privacyMatters');
  String get privacyDescription => translate('privacyDescription');
  String get dataOnDevice => translate('dataOnDevice');
  String get dataOnDeviceDesc => translate('dataOnDeviceDesc');
  String get multiplayerMode => translate('multiplayerMode');
  String get multiplayerModeDesc => translate('multiplayerModeDesc');
  String get noAds => translate('noAds');
  String get noAdsDesc => translate('noAdsDesc');
  String get customizeExperience => translate('customizeExperience');
  String get usageStats => translate('usageStats');
  String get usageStatsDesc => translate('usageStatsDesc');
  String get newsNotifications => translate('newsNotifications');
  String get newsNotificationsDesc => translate('newsNotificationsDesc');
  String get byContinuing => translate('byContinuing');
  String get privacyPolicy => translate('privacyPolicy');
  String get and => translate('and');
  String get termsConditions => translate('termsConditions');
  String get reject => translate('reject');
  String get acceptContinue => translate('acceptContinue');
  String get consentRequired => translate('consentRequired');
  String get consentRequiredDesc => translate('consentRequiredDesc');
  String get essentialDataOnly => translate('essentialDataOnly');
  String get exit => translate('exit');
  String get reviewAgain => translate('reviewAgain');
  
  // ===== WELCOME Y PERFIL =====
  String get whatsYourName => translate('whatsYourName');
  String get yourName => translate('yourName');
  String get chooseAvatar => translate('chooseAvatar');
  String get selectLanguage => translate('selectLanguage');
  String get continueBtn  => translate('continueButton');
  String get enterNamePlease => translate('enterNamePlease');
  String get nameTooShort => translate('nameTooShort');
  
  // ===== MULTIJUGADOR =====
  String get createRoom => translate('createRoom');
  String get joinRoom => translate('joinRoom');
  String get enterCode => translate('enterCode');
  String get askCodeFromHost => translate('askCodeFromHost');
  String get join => translate('join');
  String get or => translate('or');
  String get scanQR => translate('scanQR');
  String get codesExpire => translate('codesExpire');
  String get roomExpires24h => translate('roomExpires24h');
  String get roomCode => translate('roomCode');
  String get shareThisCode => translate('shareThisCode');
  String get copyCode => translate('copyCode');
  String get playersInRoom => translate('playersInRoom');
  String get shareCode => translate('shareCode');
  String get goToWaitingRoom => translate('goToWaitingRoom');
  String get waitingForPlayers => translate('waitingForPlayers');
  String get codeCopied => translate('codeCopied');
  String get joinMyGame => translate('joinMyGame');
  String get letrixaInvitation => translate('letrixaInvitation');
  String get cancelRoom => translate('cancelRoom');
  String get cancelRoomWarning => translate('cancelRoomWarning');
  String get stayInRoom => translate('stayInRoom');
  String get cancelRoomConfirm => translate('cancelRoomConfirm');
  String get roomCancelled => translate('roomCancelled');
  String get errorCancellingRoom => translate('errorCancellingRoom');
  
  // ===== DAILY CHALLENGE =====
  String get dailyChallenge => translate('dailyChallenge');
  String get challenge => translate('challenge');
  String get challengeCompleted => translate('challengeCompleted');
  String get congratulations => translate('congratulations');
  String get gameOver => translate('gameOver');
  String get correctIn => translate('correctIn');
  String get attempt => translate('attempt');
  String get attempts => translate('attempts');
  String get notCorrect => translate('notCorrect');
  String get completedIn => translate('completedIn');
  String get comeTomorrow => translate('comeTomorrow');
  String get tryOtherLanguage => translate('tryOtherLanguage');
  String get find7Letters => translate('find7Letters');
  String get tapLetters => translate('tapLetters');
  String get must7Letters => translate('must7Letters');
  String get wordWas => translate('wordWas');
  String get didntFind => translate('didntFind');
  String get keepTrying => translate('keepTrying');
  String get submit => translate('submit');
  String get close => translate('close');
  String get share => translate('share');
  String get canYouDoBetter => translate('canYouDoBetter');
  String get errorSharing => translate('errorSharing');
  
  // ===== PERFIL Y ESTADÍSTICAS =====
  String get profile => translate('profile');
  String get wordsFound => translate('wordsFound');
  String get changeLanguage => translate('changeLanguage');
  String get selectPreferredLanguage => translate('selectPreferredLanguage');
  String get generalStats => translate('generalStats');
  String get wins => translate('wins');
  String get words => translate('words');
  String get wordsByLength => translate('wordsByLength');
  String get topWords => translate('topWords');
  String get noWords => translate('noWords');
  String get games => translate('games');
  String get attemptsDistribution => translate('attemptsDistribution');
  String get editProfile => translate('editProfile');
  String get name => translate('name');
  String get cancel => translate('cancel');
  String get save => translate('save');
  
  // ===== PRÁCTICA Y RESULTADOS =====
  String get practiceResults => translate('practiceResults');
  String get timeUp => translate('timeUp');
  String get points => translate('points');
  String get board => translate('board');
  String get yourFoundWords => translate('yourFoundWords');
  String get noWordsFound => translate('noWordsFound');
  String get possibleWords => translate('possibleWords');
  String get hideWords => translate('hideWords');
  String get showAllWords => translate('showAllWords');
  String get home => translate('home');
  String get playAgain => translate('playAgain');
  String get letters => translate('letters');
  String get chooseBoardSize => translate('chooseBoardSize');
  String get oneMinute => translate('oneMinute');
  String get oneHalfMinutes => translate('oneHalfMinutes');
  String get twoMinutes => translate('twoMinutes');
  
  // ===== CÓMO JUGAR =====
  String get howToPlay => translate('howToPlay');
  String get gameRules => translate('gameRules');
  String get objective => translate('objective');
  String get objectiveDescription => translate('objectiveDescription');
  String get howToSelect => translate('howToSelect');
  String get howToSelectDescription => translate('howToSelectDescription');
  String get wordRules => translate('wordRules');
  String get wordRulesDescription => translate('wordRulesDescription');
  String get scoring => translate('scoring');
  String get scoringDescription => translate('scoringDescription');
  String get tips => translate('tips');
  String get tipsDescription => translate('tipsDescription');
  String get gotIt => translate('gotIt');
  
  // ===== HOME SCREEN =====
  String get hello => translate('hello');
  String get player => translate('player');
  String get selectGameMode => translate('selectGameMode');
  String get practiceMode => translate('practiceMode');
  String get practiceModeDesc => translate('practiceModeDesc');
  String get multiplayerButton => translate('multiplayerButton');
  String get multiplayerDesc => translate('multiplayerDesc');
  String get dailyChallengeButton => translate('dailyChallengeButton');
  String get dailyChallengeDesc => translate('dailyChallengeDesc');
  String get motivationalPhrase => translate('motivationalPhrase');
  
  // ===== TUTORIAL =====
  String get tutorialSkip => translate('tutorialSkip');
  String get tutorialNext => translate('tutorialNext');
  String get tutorialStart => translate('tutorialStart');
  String get tutorialStep1Title => translate('tutorialStep1Title');
  String get tutorialStep1Desc => translate('tutorialStep1Desc');
  String get tutorialStep2Title => translate('tutorialStep2Title');
  String get tutorialStep2Desc => translate('tutorialStep2Desc');
  String get tutorialStep3Title => translate('tutorialStep3Title');
  String get tutorialStep3Desc => translate('tutorialStep3Desc');
  String get tutorialStep4Title => translate('tutorialStep4Title');
  String get tutorialStep4Desc => translate('tutorialStep4Desc');
  String get tutorialValidCorrect => translate('tutorialValidCorrect');
  String get tutorialValidRepeated => translate('tutorialValidRepeated');
  String get tutorialValidInvalid => translate('tutorialValidInvalid');
  String get tutorialModeMultiplayer => translate('tutorialModeMultiplayer');
  String get tutorialModePractice => translate('tutorialModePractice');
  String get tutorialModeDailyChallenge => translate('tutorialModeDailyChallenge');
  String get tutorialScoringTitle => translate('tutorialScoringTitle');
  String get tutorialScoringDesc => translate('tutorialScoringDesc');
  String get tutorialRankingsTitle => translate('tutorialRankingsTitle');
  String get tutorialRankingsDesc => translate('tutorialRankingsDesc');

  // ===== RANKINGS =====
  String get rankingsTitle => translate('rankingsTitle');
  String get rankingsGlobal => translate('rankingsGlobal');
  String get rankingsDaily => translate('rankingsDaily');
  String get rankingsMyLeague => translate('rankingsMyLeague');
  String get rankingsNoData => translate('rankingsNoData');
  String get rankingsMyPosition => translate('rankingsMyPosition');

  // ===================================================================
// NUEVOS GETTERS PARA AGREGAR A app_localizations.dart
// Agregar después de los getters existentes (línea ~230)
// ===================================================================

  // ===== BOTTOM BAR =====
  String get bottomHome => translate('bottomHome');
  String get bottomAchievements => translate('bottomAchievements');
  String get bottomProfile => translate('bottomProfile');
  String get bottomSettings => translate('bottomSettings');
  
  // ===== SETTINGS =====
  String get settings => translate('settings');
  String get sounds => translate('sounds');
  String get masterVolume => translate('masterVolume');
  String get tapSound => translate('tapSound');
  String get successSound => translate('successSound');
  String get errorSound => translate('errorSound');
  String get celebrationMusic => translate('celebrationMusic');
  String get notifications => translate('notifications');
  String get dailyReminder => translate('dailyReminder');
  String get dailyReminders => translate('dailyReminders');
  String get reminderTime => translate('reminderTime');
  String get tapToChange => translate('tapToChange');
  String get notificationsEnabled => translate('notificationsEnabled');
  String get notificationsDisabled => translate('notificationsDisabled');
  String get information => translate('information');
  String get aboutLetrixa => translate('aboutLetrixa');
  String get versionLegalInfo => translate('versionLegalInfo');
  
  // ===== ACHIEVEMENTS =====
  String get achievements => translate('achievements');
  String get unlocked => translate('unlocked');
  String get totalProgress => translate('totalProgress');
  String get noAchievements => translate('noAchievements');
  String get achievementUnlocked => translate('achievementUnlocked');
  String get categoryWords => translate('categoryWords');
  String get categoryGames => translate('categoryGames');
  String get categoryStreak => translate('categoryStreak');
  String get categoryDailyChallenge => translate('categoryDailyChallenge');
  String get categorySocial => translate('categorySocial');
  String get level => translate('level');
  String get currentLevel => translate('currentLevel');
  String get nextLevel => translate('nextLevel');
  String get levelProgress => translate('levelProgress');
  String get maxLevelReached => translate('maxLevelReached');
  String get viewLevels => translate('viewLevels');
  
  // ===== PLAYER LEVELS =====
  String get levelApprentice => translate('levelApprentice');
  String get levelWordHunter => translate('levelWordHunter');
  String get levelNoviceScribe => translate('levelNoviceScribe');
  String get levelEmergingPoet => translate('levelEmergingPoet');
  String get levelBuddingLiterate => translate('levelBuddingLiterate');
  String get levelSkilledOrator => translate('levelSkilledOrator');
  String get levelVerboseMaster => translate('levelVerboseMaster');
  String get levelLexicalScholar => translate('levelLexicalScholar');
  String get levelGrammarSage => translate('levelGrammarSage');
  String get levelProseVirtuoso => translate('levelProseVirtuoso');
  String get levelDictionaryGuardian => translate('levelDictionaryGuardian');
  String get levelLinguisticArchitect => translate('levelLinguisticArchitect');
  String get levelWordMagician => translate('levelWordMagician');
  String get levelSyntaxEmperor => translate('levelSyntaxEmperor');
  String get levelLexicalLegend => translate('levelLexicalLegend');
  
  // ===== ACHIEVEMENT TITLES & DESCRIPTIONS =====
  // Palabras básicas
  String get achFirstWord => translate('achFirstWord');
  String get achFirstWordDesc => translate('achFirstWordDesc');
  String get achWordCollector10 => translate('achWordCollector10');
  String get achWordCollector10Desc => translate('achWordCollector10Desc');
  String get achWordCollector50 => translate('achWordCollector50');
  String get achWordCollector50Desc => translate('achWordCollector50Desc');
  String get achWordCollector100 => translate('achWordCollector100');
  String get achWordCollector100Desc => translate('achWordCollector100Desc');
  String get achWordCollector250 => translate('achWordCollector250');
  String get achWordCollector250Desc => translate('achWordCollector250Desc');
  String get achWordCollector500 => translate('achWordCollector500');
  String get achWordCollector500Desc => translate('achWordCollector500Desc');
  String get achWordCollector1000 => translate('achWordCollector1000');
  String get achWordCollector1000Desc => translate('achWordCollector1000Desc');
  String get achWordCollector2500 => translate('achWordCollector2500');
  String get achWordCollector2500Desc => translate('achWordCollector2500Desc');
  String get achWordCollector5000 => translate('achWordCollector5000');
  String get achWordCollector5000Desc => translate('achWordCollector5000Desc');
  String get achWordCollector7500 => translate('achWordCollector7500');
  String get achWordCollector7500Desc => translate('achWordCollector7500Desc');
  String get achWordCollector10000 => translate('achWordCollector10000');
  String get achWordCollector10000Desc => translate('achWordCollector10000Desc');
  String get achWordCollector15000 => translate('achWordCollector15000');
  String get achWordCollector15000Desc => translate('achWordCollector15000Desc');
  String get achWordCollector25000 => translate('achWordCollector25000');
  String get achWordCollector25000Desc => translate('achWordCollector25000Desc');
  String get achWordCollector50000 => translate('achWordCollector50000');
  String get achWordCollector50000Desc => translate('achWordCollector50000Desc');
  String get achWordCollector100000 => translate('achWordCollector100000');
  String get achWordCollector100000Desc => translate('achWordCollector100000Desc');
  
  // Palabras largas 6+
  String get achLongWord6 => translate('achLongWord6');
  String get achLongWord6Desc => translate('achLongWord6Desc');
  String get achLongWords10_6 => translate('achLongWords10_6');
  String get achLongWords10_6Desc => translate('achLongWords10_6Desc');
  String get achLongWords50_6 => translate('achLongWords50_6');
  String get achLongWords50_6Desc => translate('achLongWords50_6Desc');
  String get achLongWords100_6 => translate('achLongWords100_6');
  String get achLongWords100_6Desc => translate('achLongWords100_6Desc');
  String get achLongWords250_6 => translate('achLongWords250_6');
  String get achLongWords250_6Desc => translate('achLongWords250_6Desc');
  
  // Palabras largas 7+
  String get achLongWord7 => translate('achLongWord7');
  String get achLongWord7Desc => translate('achLongWord7Desc');
  String get achLongWords10_7 => translate('achLongWords10_7');
  String get achLongWords10_7Desc => translate('achLongWords10_7Desc');
  String get achLongWords25_7 => translate('achLongWords25_7');
  String get achLongWords25_7Desc => translate('achLongWords25_7Desc');
  String get achLongWords50_7 => translate('achLongWords50_7');
  String get achLongWords50_7Desc => translate('achLongWords50_7Desc');
  String get achLongWords100_7 => translate('achLongWords100_7');
  String get achLongWords100_7Desc => translate('achLongWords100_7Desc');
  String get achLongWords250_7 => translate('achLongWords250_7');
  String get achLongWords250_7Desc => translate('achLongWords250_7Desc');
  
  // Palabras largas 8+
  String get achLongWord8 => translate('achLongWord8');
  String get achLongWord8Desc => translate('achLongWord8Desc');
  String get achLongWords5_8 => translate('achLongWords5_8');
  String get achLongWords5_8Desc => translate('achLongWords5_8Desc');
  String get achLongWords10_8 => translate('achLongWords10_8');
  String get achLongWords10_8Desc => translate('achLongWords10_8Desc');
  String get achLongWords25_8 => translate('achLongWords25_8');
  String get achLongWords25_8Desc => translate('achLongWords25_8Desc');
  String get achLongWords50_8 => translate('achLongWords50_8');
  String get achLongWords50_8Desc => translate('achLongWords50_8Desc');
  String get achLongWords100_8 => translate('achLongWords100_8');
  String get achLongWords100_8Desc => translate('achLongWords100_8Desc');
  String get achLongWords250_8 => translate('achLongWords250_8');
  String get achLongWords250_8Desc => translate('achLongWords250_8Desc');
  
  // Multijugador
  String get achMultiplayerFirst => translate('achMultiplayerFirst');
  String get achMultiplayerFirstDesc => translate('achMultiplayerFirstDesc');
  String get achMultiplayerWin => translate('achMultiplayerWin');
  String get achMultiplayerWinDesc => translate('achMultiplayerWinDesc');
  String get achMultiplayerWins5 => translate('achMultiplayerWins5');
  String get achMultiplayerWins5Desc => translate('achMultiplayerWins5Desc');
  String get achMultiplayerWins10 => translate('achMultiplayerWins10');
  String get achMultiplayerWins10Desc => translate('achMultiplayerWins10Desc');
  String get achMultiplayerWins25 => translate('achMultiplayerWins25');
  String get achMultiplayerWins25Desc => translate('achMultiplayerWins25Desc');
  String get achMultiplayerWins50 => translate('achMultiplayerWins50');
  String get achMultiplayerWins50Desc => translate('achMultiplayerWins50Desc');
  String get achMultiplayerWins100 => translate('achMultiplayerWins100');
  String get achMultiplayerWins100Desc => translate('achMultiplayerWins100Desc');
  String get achMultiplayerWins250 => translate('achMultiplayerWins250');
  String get achMultiplayerWins250Desc => translate('achMultiplayerWins250Desc');
  String get achMultiplayerWins500 => translate('achMultiplayerWins500');
  String get achMultiplayerWins500Desc => translate('achMultiplayerWins500Desc');
  
  // Daily Challenge - Rachas
  String get achDailyStreak3 => translate('achDailyStreak3');
  String get achDailyStreak3Desc => translate('achDailyStreak3Desc');
  String get achDailyStreak7 => translate('achDailyStreak7');
  String get achDailyStreak7Desc => translate('achDailyStreak7Desc');
  String get achDailyStreak14 => translate('achDailyStreak14');
  String get achDailyStreak14Desc => translate('achDailyStreak14Desc');
  String get achDailyStreak30 => translate('achDailyStreak30');
  String get achDailyStreak30Desc => translate('achDailyStreak30Desc');
  String get achDailyStreak60 => translate('achDailyStreak60');
  String get achDailyStreak60Desc => translate('achDailyStreak60Desc');
  String get achDailyStreak100 => translate('achDailyStreak100');
  String get achDailyStreak100Desc => translate('achDailyStreak100Desc');
  String get achDailyStreak365 => translate('achDailyStreak365');
  String get achDailyStreak365Desc => translate('achDailyStreak365Desc');
  
  // Daily Challenge - Total
  String get achDailyFirst => translate('achDailyFirst');
  String get achDailyFirstDesc => translate('achDailyFirstDesc');
  String get achDailyTotal10 => translate('achDailyTotal10');
  String get achDailyTotal10Desc => translate('achDailyTotal10Desc');
  String get achDailyTotal25 => translate('achDailyTotal25');
  String get achDailyTotal25Desc => translate('achDailyTotal25Desc');
  String get achDailyTotal50 => translate('achDailyTotal50');
  String get achDailyTotal50Desc => translate('achDailyTotal50Desc');
  String get achDailyTotal100 => translate('achDailyTotal100');
  String get achDailyTotal100Desc => translate('achDailyTotal100Desc');
  String get achDailyTotal250 => translate('achDailyTotal250');
  String get achDailyTotal250Desc => translate('achDailyTotal250Desc');
  
  // Especial
  String get achDailyFirstTry => translate('achDailyFirstTry');
  String get achDailyFirstTryDesc => translate('achDailyFirstTryDesc');

  // ===== UPDATE BANNER =====
  String get updateAvailable => translate('updateAvailable');
  String get tapToUpdate => translate('tapToUpdate');

  // ===== ABOUT SCREEN =====
  String get aboutTitle => translate('aboutTitle');
  String get aboutVersion => translate('aboutVersion');
  String get aboutTagline => translate('aboutTagline');
  String get aboutSectionTitle => translate('aboutSectionTitle');
  String get aboutDescription => translate('aboutDescription');
  String get aboutDeveloper => translate('aboutDeveloper');
  String get aboutDeveloperLocation => translate('aboutDeveloperLocation');
  String get aboutLegal => translate('aboutLegal');
  String get aboutPrivacySubtitle => translate('aboutPrivacySubtitle');
  String get aboutTermsSubtitle => translate('aboutTermsSubtitle');
  String get aboutLicenses => translate('aboutLicenses');
  String get aboutLicensesSubtitle => translate('aboutLicensesSubtitle');
  String get aboutShareTitle => translate('aboutShareTitle');
  String get aboutSharePrompt => translate('aboutSharePrompt');
  String get aboutShareButton => translate('aboutShareButton');
  String get aboutShareMessage => translate('aboutShareMessage');
  String get aboutShareSubject => translate('aboutShareSubject');
  String get aboutRightsReserved => translate('aboutRightsReserved');
  String get aboutMadeWith => translate('aboutMadeWith');

// ===================================================================
// FIN DE NUEVOS GETTERS
// ===================================================================
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Debe incluir TODOS los idiomas soportados. Si falta uno (p. ej. 'tr'),
    // el delegate no carga y AppLocalizations.of(context)! revienta con
    // "Null check operator used on a null value" al navegar tras elegirlo.
    return const ['es', 'en', 'fr', 'de', 'pt', 'it', 'nl', 'id', 'tr', 'pl']
        .contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}