# API_REFERENCE

## Convención general

- Todos los servicios actuales están implementados como clases con métodos `static`.
- No requieren instanciación ni singleton explícito.
- Persistencia principal: `SharedPreferences`.
- Backend remoto (multijugador): `Supabase`.

## AchievementService (`lib/services/achievement_service.dart`)

Dependencias: `SharedPreferences`, `StatsService`, `DailyChallengeService`, `Achievement`, `PlayerLevel`.

Métodos públicos:

- `List<Achievement> getAllAchievements()`
- `Future<List<Achievement>> loadAchievements()`
- `Future<List<Achievement>> updateProgress(String achievementId, int value)`
- `Future<List<Achievement>> setProgress(String achievementId, int value)`
- `Future<List<Achievement>> getPendingAchievements()`
- `Future<bool> hasPendingAchievements()`
- `Future<void> checkAchievements()`
- `Future<int> getTotalPoints()`
- `Future<Map<AchievementCategory, List<Achievement>>> getAchievementsByCategory()`
- `Future<PlayerLevel> getCurrentPlayerLevel()`
- `Future<Map<String, dynamic>> getLevelProgress()`
- `Future<void> resetAllAchievements()`

Ejemplo:

```dart
await AchievementService.updateProgress('daily_first', 1);
final pending = await AchievementService.getPendingAchievements();
```

## AudioService (`lib/services/audio_service.dart`)

Dependencias: `audioplayers`, `SharedPreferences`.

Métodos públicos:

- `Future<void> initialize()`
- `Future<Map<String, dynamic>> getSettings()`
- `Future<void> play(String name)`
- `Future<void> playBackground(String name, {bool loop = false})`
- `Future<void> stopBackground()`
- `Future<void> stopAll()`
- `Future<void> setMasterVolume(dynamic volume)`
- `Future<void> setMasterSoundEnabled(bool enabled)`
- `Future<void> setTapSound(bool enabled)`
- `Future<void> setSuccessSound(bool enabled)`
- `Future<void> setErrorSound(bool enabled)`
- `Future<void> setCelebrationSound(bool enabled)`
- `Future<void> setTapEnabled(bool enabled)`
- `Future<void> setSuccessEnabled(bool enabled)`
- `Future<void> setErrorEnabled(bool enabled)`
- `Future<void> setBackgroundEnabled(bool enabled)`
- `Future<void> setEffectsVolume(double volume)`
- `Future<void> setBackgroundVolume(double volume)`

Ejemplo:

```dart
await AudioService.play('tap');
await AudioService.playBackground('celebration', loop: true);
```

## DailyChallengeService (`lib/services/daily_challenge_service.dart`)

Dependencias: `SharedPreferences`, `DictionaryService`, `GameLanguage`.

Métodos públicos:

- `Future<String> getDailyWord(GameLanguage language)`
- `int getChallengeNumber()`
- `Future<bool> isTodayCompleted(GameLanguage language)`
- `Future<void> saveChallengeResult({required int challengeNumber, required bool won, required int attempts, required GameLanguage language, required String word})`
- `Future<Map<String, dynamic>?> getTodayResult(GameLanguage language)`
- `Future<Map<String, dynamic>> getStats(GameLanguage language)`

Ejemplo:

```dart
final word = await DailyChallengeService.getDailyWord(GameLanguage.es);
final stats = await DailyChallengeService.getStats(GameLanguage.es);
```

## DictionaryService (`lib/services/dictionary_service.dart`)

Dependencias: `rootBundle`, `SharedPreferences`, `GameLanguage`.

Métodos públicos:

- `Future<void> initialize()`
- `Future<void> initializeLanguage(GameLanguage language)`
- `void setLanguage(GameLanguage language)`
- `bool isValidWord(String word, [GameLanguage? language])`
- `Future<List<String>> getAllWords(GameLanguage language)`

Ejemplo:

```dart
await DictionaryService.initializeLanguage(GameLanguage.enGB);
final ok = DictionaryService.isValidWord('HELLO', GameLanguage.enGB);
```

## GameService (`lib/services/game_service.dart`)

Dependencias: `GameLanguage`, `GameConfig`, `DictionaryService`.

Métodos públicos:

- `List<List<String>> generateBoard(int size)`
- `bool isPathAdjacent(List<Map<String, int>> path)`
- `Future<Map<String, dynamic>> generateBoardWithBonus(int size, GameLanguage language)`
- `Map<String, dynamic>? tryPlaceWord(List<List<String>> board, String word, int size)`
- `Future<Map<int, List<String>>> findAllPossibleWords(List<List<String>> board, GameLanguage language)`
- `List<String> findAllWords(List<List<String>> board, GameLanguage language)`
- `bool isValidPath(List<List<String>> board, List<Map<String, int>> path)`
- `int calculateScore(String word)`

Ejemplo:

```dart
final board = GameService.generateBoard(4);
final score = GameService.calculateScore('LETRIXA');
```

## GdprService (`lib/services/gdpr_service.dart`)

Métodos públicos:

- `Future<bool> hasGivenConsent()`
- `Future<void> giveConsent()`
- `Future<void> revokeConsent()`
- `Future<DateTime?> getConsentDate()`
- `bool isLikelyInEU()`

## HapticService (`lib/services/haptic_service.dart`)

Métodos públicos:

- `Future<void> light()`
- `Future<void> medium()`
- `Future<void> heavy()`
- `Future<void> success()`
- `Future<void> error()`

Nota: actualmente son no-op (sin vibración real).

## InitializationService (`lib/services/initialization_service.dart`)

Dependencias: `SettingsService`, `DictionaryService`.

Métodos públicos:

- `Future<void> initialize()`
- `Future<bool> checkConnectivity()`

## MascotService (`lib/services/mascot_service.dart`)

Dependencias: `AppLocalizations`, `MascotMood`, `GameLanguage`.

Métodos públicos:

- `MascotData getDailyChallengeData({required BuildContext context, required bool isSuccess, required int attempts, GameLanguage? language})`
- `MascotData getPracticeData({required BuildContext context, required int wordsFound, required int totalScore, required int boardSize, GameLanguage? language})`

## MotivationalQuotesService (`lib/services/motivational_quotes_service.dart`)

Métodos públicos:

- `String getDailyQuote()`

## NotificationService (`lib/services/notification_service.dart`)

Dependencias: `flutter_local_notifications`, `permission_handler`, `SharedPreferences`.

Métodos públicos:

- `Future<void> initialize()`
- `Future<bool> requestPermissions()`
- `Future<bool> areNotificationsEnabled()`
- `Future<void> setNotificationsEnabled(bool enabled)`
- `Future<Map<String, int>> getPreferredTime()`
- `Future<void> setPreferredTime(int hour, int minute)`
- `Future<void> scheduleDailyReminder()`
- `Future<void> showAchievementNotification({required int id, required String title, required String body})`
- `Future<bool> showTestNotification()`
- `Future<void> cancelInactivityReminder()`
- `Future<void> cancelAllNotifications()`

## ReconnectionService (`lib/services/reconnection_service.dart`)

Dependencias: `connectivity_plus`, `supabase_flutter`.

Métodos públicos:

- `void initialize()`
- `void addReconnectionCallback(Function() callback)`
- `void removeReconnectionCallback(Function() callback)`
- `Future<bool> reconnectToSupabase()`
- `Future<bool> checkCurrentConnectivity()`
- `Future<List<ConnectivityResult>> getCurrentConnectionTypes()`
- `void dispose()`

## RoomCleanupService (`lib/services/room_cleanup_service.dart`)

Dependencias: `supabase_flutter`.

Métodos públicos:

- `Future<void> cleanupOldRooms()`
- `Future<bool> isRoomExpired(String roomCode)`
- `Future<Map<String, dynamic>?> validateRoom(String roomCode)`

## SettingsService (`lib/services/settings_service.dart`)

Dependencias: `SharedPreferences`.

Métodos públicos:

- `Future<Map<String, bool>> getSettings()`
- `Future<void> setSetting(String key, bool value)`
- `Future<bool> getSoundEnabled()`
- `Future<void> setSoundEnabled(bool enabled)`
- `Future<bool> getHapticEnabled()`
- `Future<void> setHapticEnabled(bool enabled)`
- `Future<void> resetToDefaults()`

## StatsService (`lib/services/stats_service.dart`)

Dependencias: `SharedPreferences`, `dart:convert`.

Métodos públicos:

- `Future<void> updatePracticeStats({required int wordsFound, required int totalScore, required int boardSize, required int timeSpent})`
- `Future<void> updateMultiplayerStats({required int wordsFound, required int totalScore, required bool won, required int boardSize})`
- `Future<void> updateDailyChallengeStats({required bool completed, required int attempts, required int wordsFound, required int totalScore})`
- `Future<Map<String, dynamic>> getStats()`
- `Future<Map<String, dynamic>> getPracticeStatsBySize(int size)`
- `Future<Map<String, dynamic>> getMultiplayerStats()`
- `Future<Map<String, dynamic>> getPracticeStats()`
- `Future<Map<String, dynamic>> getDailyChallengeStats()`
- `Future<double> getWinPercentage()`
- `Future<Map<int, double>> getWordsPercentageByLength()`
- `Future<int> getTotalWordsFound()`
- `Future<int> getTotalGamesPlayed()`
- `Future<int> getTotalGamesWon()`
- `Future<List<MapEntry<String, int>>> getTopWords()`
- `Future<void> saveWordToHistory(String word)`
- `Future<void> saveGame({required bool won, required List<String> words, required int totalScore, int? boardSize, int? timeSpent})`
- `Future<void> resetStats()`
- `Future<String> exportStats()`
- `Future<void> importStats(String jsonString)`
- `Future<Map<String, dynamic>> getSummary()`
- `Future<bool> isNewRecord(int score)`
- `Future<String> getPlayerLevel()`
- `Future<Map<String, dynamic>> getLevelProgress()`

## TutorialService (`lib/services/tutorial_service.dart`)

Métodos públicos:

- `Future<bool> shouldShowTutorial()`
- `Future<void> completeTutorial()`
- `Future<void> resetTutorial()`

## WordDefinitionService (`lib/services/word_definition_service.dart`)

Métodos públicos:

- `String? getDefinition(String word, GameLanguage language)`
- `String getGenericDefinition(String word, GameLanguage language)`
- `bool hasDefinition(String word, GameLanguage language)`
- `List<String> getDefinedWords(GameLanguage language)`
- `String getFullDefinition(String word, GameLanguage language)`

