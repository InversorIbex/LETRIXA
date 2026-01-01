import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  // Home Screen
  String get homeTitle => _getText('homeTitle');
  String get enterYourName => _getText('enterYourName');
  String get chooseYourAvatar => _getText('chooseYourAvatar');
  String get continueButton => _getText('continueButton');
  String get createGame => _getText('createGame');
  String get joinGame => _getText('joinGame');
  String get practiceMode => _getText('practiceMode');
  String get profile => _getText('profile');

  // Create Room Screen
  String get createRoomTitle => _getText('createRoomTitle');
  String get chooseLanguage => _getText('chooseLanguage');
  String get chooseBoardSize => _getText('chooseBoardSize');
  String get createRoomButton => _getText('createRoomButton');
  String get roomCodeTitle => _getText('roomCodeTitle');
  String get shareThisCode => _getText('shareThisCode');
  String get playersInRoom => _getText('playersInRoom');
  String get goToWaitingRoom => _getText('goToWaitingRoom');
  String get minutes => _getText('minutes');

  // Join Room Screen
  String get joinRoomTitle => _getText('joinRoomTitle');
  String get enterRoomCode => _getText('enterRoomCode');
  String get joinButton => _getText('joinButton');
  String get scanQRCode => _getText('scanQRCode');

  // Waiting Room Screen
  String get waitingRoomTitle => _getText('waitingRoomTitle');
  String get waitingForPlayers => _getText('waitingForPlayers');
  String get startGame => _getText('startGame');
  String get waitingForHost => _getText('waitingForHost');

  // Game Screen
  String get roundTitle => _getText('roundTitle');
  String get yourWords => _getText('yourWords');
  String get touchLettersToFormWords => _getText('touchLettersToFormWords');
  String get wordAlreadyFound => _getText('wordAlreadyFound');
  String get invalidWord => _getText('invalidWord');
  String get validWord => _getText('validWord');
  String get roundBreakTitle => _getText('roundBreakTitle');
  String get roundScore => _getText('roundScore');
  String get continueToRound => _getText('continueToRound');
  String get viewFinalResults => _getText('viewFinalResults');
  String get waitingForHostToContinue => _getText('waitingForHostToContinue');
  String get waitingForHostToFinish => _getText('waitingForHostToFinish');
  String get longestWordOnBoard => _getText('longestWordOnBoard');
  String get points => _getText('points');
  String get words => _getText('words');
  String get host => _getText('host');

  // Results Screen
  String get finalResults => _getText('finalResults');
  String get finalScore => _getText('finalScore');
  String get shareResults => _getText('shareResults');
  String get backToHome => _getText('backToHome');
  String get longestWordFound => _getText('longestWordFound');

  // Profile Screen
  String get profileTitle => _getText('profileTitle');
  String get generalStats => _getText('generalStats');
  String get gamesWon => _getText('gamesWon');
  String get totalWords => _getText('totalWords');
  String get wordsByLength => _getText('wordsByLength');
  String get letters => _getText('letters');
  String get topWords => _getText('topWords');
  String get mostFoundWords => _getText('mostFoundWords');
  String get noWordsFoundYet => _getText('noWordsFoundYet');
  String get changeLanguage => _getText('changeLanguage');

  // Practice Screen
  String get practiceTitle => _getText('practiceTitle');
  String get practiceResults => _getText('practiceResults');
  String get newPractice => _getText('newPractice');
  String get hint => _getText('hint');
  String get hints => _getText('hints');

  // Info/Tutorial Screen
  String get howToPlay => _getText('howToPlay');
  String get gameRules => _getText('gameRules');
  String get objective => _getText('objective');
  String get objectiveDescription => _getText('objectiveDescription');
  String get howToSelect => _getText('howToSelect');
  String get howToSelectDescription => _getText('howToSelectDescription');
  String get wordRules => _getText('wordRules');
  String get wordRulesDescription => _getText('wordRulesDescription');
  String get scoring => _getText('scoring');
  String get scoringDescription => _getText('scoringDescription');
  String get tips => _getText('tips');
  String get tipsDescription => _getText('tipsDescription');
  String get gotIt => _getText('gotIt');

  // Common
  String get loading => _getText('loading');
  String get error => _getText('error');
  String get cancel => _getText('cancel');
  String get confirm => _getText('confirm');
  String get save => _getText('save');
  String get info => _getText('info');
  String get editProfile => _getText('editProfile');

  String _getText(String key) {
    switch (locale.languageCode) {
      case 'en':
        return _englishTexts[key] ?? key;
      case 'fr':
        return _frenchTexts[key] ?? key;
      case 'es':
      default:
        return _spanishTexts[key] ?? key;
    }
  }

  static const Map<String, String> _spanishTexts = {
    'homeTitle': 'LETRIXA',
    'enterYourName': 'Tu nombre',
    'chooseYourAvatar': 'Elige tu avatar',
    'continueButton': 'Continuar',
    'createGame': 'Crear Partida',
    'joinGame': 'Unirse a Partida',
    'practiceMode': 'Modo Práctica',
    'profile': 'Perfil',
    'createRoomTitle': 'Crear Partida',
    'chooseLanguage': 'Elige el idioma',
    'chooseBoardSize': 'Elige el tamaño del tablero',
    'createRoomButton': 'Crear Sala',
    'roomCodeTitle': 'Código de Sala',
    'shareThisCode': 'Comparte este código',
    'playersInRoom': 'Jugadores en sala',
    'goToWaitingRoom': 'Ir a Sala de Espera',
    'minutes': 'minutos',
    'joinRoomTitle': 'Unirse a Partida',
    'enterRoomCode': 'Ingresa el código de la sala',
    'joinButton': 'Unirse',
    'scanQRCode': 'Escanear código QR',
    'waitingRoomTitle': 'Sala de Espera',
    'waitingForPlayers': 'Esperando jugadores...',
    'startGame': 'Iniciar Partida',
    'waitingForHost': 'Esperando a que el host inicie la partida...',
    'roundTitle': 'Ronda',
    'yourWords': 'Tus palabras',
    'touchLettersToFormWords': 'Toca las letras para formar palabras',
    'wordAlreadyFound': 'Palabra ya encontrada',
    'invalidWord': 'Palabra inválida',
    'validWord': 'Palabra válida',
    'roundBreakTitle': 'Resultados',
    'roundScore': 'Puntuación de la ronda',
    'continueToRound': 'Continuar a Ronda',
    'viewFinalResults': 'Ver Resultados Finales',
    'waitingForHostToContinue': 'Esperando a que el host continúe...',
    'waitingForHostToFinish': 'Esperando a que el host finalice el juego...',
    'longestWordOnBoard': 'Palabra más larga del tablero',
    'points': 'puntos',
    'words': 'palabras',
    'host': 'HOST',
    'finalResults': 'Resultados Finales',
    'finalScore': 'Puntuación Final',
    'shareResults': 'Compartir Resultados',
    'backToHome': 'Volver al Inicio',
    'longestWordFound': 'Palabra más larga encontrada',
    'profileTitle': 'Perfil',
    'generalStats': 'Estadísticas Generales',
    'gamesWon': 'Partidas Ganadas',
    'totalWords': 'Total de Palabras',
    'wordsByLength': 'Palabras por Longitud',
    'letters': 'letras',
    'topWords': 'Top 10 Palabras Más Encontradas',
    'mostFoundWords': 'Palabras más encontradas',
    'noWordsFoundYet': 'Aún no has encontrado palabras',
    'changeLanguage': 'Cambiar Idioma',
    'practiceTitle': 'Modo Práctica',
    'practiceResults': 'Resultados de Práctica',
    'newPractice': 'Nueva Práctica',
    'hint': 'Pista',
    'hints': 'Pistas',
    'howToPlay': 'Cómo Jugar',
    'gameRules': 'Reglas del Juego',
    'objective': 'Objetivo',
    'objectiveDescription': 'Encuentra tantas palabras como puedas conectando letras adyacentes en el tablero. Las palabras deben tener al menos 3 letras.',
    'howToSelect': 'Cómo Seleccionar Letras',
    'howToSelectDescription': 'Toca las letras una por una o arrastra el dedo sobre el tablero para formar palabras. Las letras deben ser adyacentes (horizontal, vertical o diagonal).',
    'wordRules': 'Reglas de Palabras',
    'wordRulesDescription': '• Las palabras deben tener al menos 3 letras\n• No puedes usar la misma celda dos veces en una palabra\n• Las palabras deben existir en el diccionario del idioma seleccionado\n• No puedes repetir palabras ya encontradas',
    'scoring': 'Puntuación',
    'scoringDescription': '• 3 letras: 1 punto\n• 4 letras: 2 puntos\n• 5 letras: 4 puntos\n• 6+ letras: 8 puntos\n¡Encuentra la palabra más larga para ganar puntos extra!',
    'tips': 'Consejos',
    'tipsDescription': '• Busca palabras largas para obtener más puntos\n• Las palabras más largas son más valiosas\n• En modo práctica, puedes usar pistas para encontrar palabras\n• Practica regularmente para mejorar tu vocabulario',
    'gotIt': 'Entendido',
    'info': 'Información',
    'editProfile': 'Editar Perfil',
    'loading': 'Cargando...',
    'error': 'Error',
    'cancel': 'Cancelar',
    'confirm': 'Confirmar',
    'save': 'Guardar',
  };

  static const Map<String, String> _englishTexts = {
    'homeTitle': 'LETRIXA',
    'enterYourName': 'Your name',
    'chooseYourAvatar': 'Choose your avatar',
    'continueButton': 'Continue',
    'createGame': 'Create Game',
    'joinGame': 'Join Game',
    'practiceMode': 'Practice Mode',
    'profile': 'Profile',
    'createRoomTitle': 'Create Game',
    'chooseLanguage': 'Choose language',
    'chooseBoardSize': 'Choose board size',
    'createRoomButton': 'Create Room',
    'roomCodeTitle': 'Room Code',
    'shareThisCode': 'Share this code',
    'playersInRoom': 'Players in room',
    'goToWaitingRoom': 'Go to Waiting Room',
    'minutes': 'minutes',
    'joinRoomTitle': 'Join Game',
    'enterRoomCode': 'Enter room code',
    'joinButton': 'Join',
    'scanQRCode': 'Scan QR Code',
    'waitingRoomTitle': 'Waiting Room',
    'waitingForPlayers': 'Waiting for players...',
    'startGame': 'Start Game',
    'waitingForHost': 'Waiting for host to start the game...',
    'roundTitle': 'Round',
    'yourWords': 'Your words',
    'touchLettersToFormWords': 'Touch letters to form words',
    'wordAlreadyFound': 'Word already found',
    'invalidWord': 'Invalid word',
    'validWord': 'Valid word',
    'roundBreakTitle': 'Results',
    'roundScore': 'Round score',
    'continueToRound': 'Continue to Round',
    'viewFinalResults': 'View Final Results',
    'waitingForHostToContinue': 'Waiting for host to continue...',
    'waitingForHostToFinish': 'Waiting for host to finish the game...',
    'longestWordOnBoard': 'Longest word on board',
    'points': 'points',
    'words': 'words',
    'host': 'HOST',
    'finalResults': 'Final Results',
    'finalScore': 'Final Score',
    'shareResults': 'Share Results',
    'backToHome': 'Back to Home',
    'longestWordFound': 'Longest word found',
    'profileTitle': 'Profile',
    'generalStats': 'General Statistics',
    'gamesWon': 'Games Won',
    'totalWords': 'Total Words',
    'wordsByLength': 'Words by Length',
    'letters': 'letters',
    'topWords': 'Top 10 Most Found Words',
    'mostFoundWords': 'Most found words',
    'noWordsFoundYet': 'No words found yet',
    'changeLanguage': 'Change Language',
    'practiceTitle': 'Practice Mode',
    'practiceResults': 'Practice Results',
    'newPractice': 'New Practice',
    'hint': 'Hint',
    'hints': 'Hints',
    'howToPlay': 'How to Play',
    'gameRules': 'Game Rules',
    'objective': 'Objective',
    'objectiveDescription': 'Find as many words as possible by connecting adjacent letters on the board. Words must be at least 3 letters long.',
    'howToSelect': 'How to Select Letters',
    'howToSelectDescription': 'Tap letters one by one or drag your finger across the board to form words. Letters must be adjacent (horizontal, vertical, or diagonal).',
    'wordRules': 'Word Rules',
    'wordRulesDescription': '• Words must be at least 3 letters long\n• You cannot use the same cell twice in a word\n• Words must exist in the selected language dictionary\n• You cannot repeat words already found',
    'scoring': 'Scoring',
    'scoringDescription': '• 3 letters: 1 point\n• 4 letters: 2 points\n• 5 letters: 4 points\n• 6+ letters: 8 points\nFind the longest word to earn extra points!',
    'tips': 'Tips',
    'tipsDescription': '• Look for long words to get more points\n• Longer words are more valuable\n• In practice mode, you can use hints to find words\n• Practice regularly to improve your vocabulary',
    'gotIt': 'Got it',
    'info': 'Info',
    'editProfile': 'Edit Profile',
    'loading': 'Loading...',
    'error': 'Error',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'save': 'Save',
  };

  static const Map<String, String> _frenchTexts = {
    'homeTitle': 'LETRIXA',
    'enterYourName': 'Votre nom',
    'chooseYourAvatar': 'Choisissez votre avatar',
    'continueButton': 'Continuer',
    'createGame': 'Créer une Partie',
    'joinGame': 'Rejoindre une Partie',
    'practiceMode': 'Mode Pratique',
    'profile': 'Profil',
    'createRoomTitle': 'Créer une Partie',
    'chooseLanguage': 'Choisissez la langue',
    'chooseBoardSize': 'Choisissez la taille du plateau',
    'createRoomButton': 'Créer une Salle',
    'roomCodeTitle': 'Code de la Salle',
    'shareThisCode': 'Partagez ce code',
    'playersInRoom': 'Joueurs dans la salle',
    'goToWaitingRoom': 'Aller à la Salle d\'Attente',
    'minutes': 'minutes',
    'joinRoomTitle': 'Rejoindre une Partie',
    'enterRoomCode': 'Entrez le code de la salle',
    'joinButton': 'Rejoindre',
    'scanQRCode': 'Scanner le Code QR',
    'waitingRoomTitle': 'Salle d\'Attente',
    'waitingForPlayers': 'En attente de joueurs...',
    'startGame': 'Démarrer la Partie',
    'waitingForHost': 'En attente que l\'hôte démarre la partie...',
    'roundTitle': 'Manche',
    'yourWords': 'Vos mots',
    'touchLettersToFormWords': 'Touchez les lettres pour former des mots',
    'wordAlreadyFound': 'Mot déjà trouvé',
    'invalidWord': 'Mot invalide',
    'validWord': 'Mot valide',
    'roundBreakTitle': 'Résultats',
    'roundScore': 'Score de la manche',
    'continueToRound': 'Continuer à la Manche',
    'viewFinalResults': 'Voir les Résultats Finaux',
    'waitingForHostToContinue': 'En attente que l\'hôte continue...',
    'waitingForHostToFinish': 'En attente que l\'hôte termine le jeu...',
    'longestWordOnBoard': 'Mot le plus long du plateau',
    'points': 'points',
    'words': 'mots',
    'host': 'HÔTE',
    'finalResults': 'Résultats Finaux',
    'finalScore': 'Score Final',
    'shareResults': 'Partager les Résultats',
    'backToHome': 'Retour à l\'Accueil',
    'longestWordFound': 'Mot le plus long trouvé',
    'profileTitle': 'Profil',
    'generalStats': 'Statistiques Générales',
    'gamesWon': 'Parties Gagnées',
    'totalWords': 'Total de Mots',
    'wordsByLength': 'Mots par Longueur',
    'letters': 'lettres',
    'topWords': 'Top 10 Mots les Plus Trouvés',
    'mostFoundWords': 'Mots les plus trouvés',
    'noWordsFoundYet': 'Aucun mot trouvé pour le moment',
    'changeLanguage': 'Changer la Langue',
    'practiceTitle': 'Mode Pratique',
    'practiceResults': 'Résultats de Pratique',
    'newPractice': 'Nouvelle Pratique',
    'hint': 'Indice',
    'hints': 'Indices',
    'howToPlay': 'Comment Jouer',
    'gameRules': 'Règles du Jeu',
    'objective': 'Objectif',
    'objectiveDescription': 'Trouvez autant de mots que possible en connectant des lettres adjacentes sur le plateau. Les mots doivent contenir au moins 3 lettres.',
    'howToSelect': 'Comment Sélectionner les Lettres',
    'howToSelectDescription': 'Appuyez sur les lettres une par une ou faites glisser votre doigt sur le plateau pour former des mots. Les lettres doivent être adjacentes (horizontal, vertical ou diagonal).',
    'wordRules': 'Règles des Mots',
    'wordRulesDescription': '• Les mots doivent contenir au moins 3 lettres\n• Vous ne pouvez pas utiliser la même cellule deux fois dans un mot\n• Les mots doivent exister dans le dictionnaire de la langue sélectionnée\n• Vous ne pouvez pas répéter des mots déjà trouvés',
    'scoring': 'Score',
    'scoringDescription': '• 3 lettres: 1 point\n• 4 lettres: 2 points\n• 5 lettres: 4 points\n• 6+ lettres: 8 points\nTrouvez le mot le plus long pour gagner des points supplémentaires!',
    'tips': 'Conseils',
    'tipsDescription': '• Cherchez des mots longs pour obtenir plus de points\n• Les mots plus longs sont plus précieux\n• En mode pratique, vous pouvez utiliser des indices pour trouver des mots\n• Pratiquez régulièrement pour améliorer votre vocabulaire',
    'gotIt': 'Compris',
    'info': 'Informations',
    'editProfile': 'Modifier le Profil',
    'loading': 'Chargement...',
    'error': 'Erreur',
    'cancel': 'Annuler',
    'confirm': 'Confirmer',
    'save': 'Enregistrer',
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['es', 'en', 'fr'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

