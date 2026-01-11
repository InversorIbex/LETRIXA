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
  String get continueBtn => translate('continueButton');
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
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['es', 'en', 'fr', 'de', 'pt'].contains(locale.languageCode);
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