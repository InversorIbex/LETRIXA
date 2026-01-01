import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/game_provider.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../l10n/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';
import '../services/game_service.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key});

  String _getRankEmoji(int position) {
    switch (position) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '$positionº';
    }
  }

  Future<void> _shareResults(BuildContext context, GameProvider gameProvider) async {
    final sortedPlayers = _getSortedPlayers(gameProvider);
    final winner = sortedPlayers.isNotEmpty ? sortedPlayers.first : null;
    
    if (winner == null) return;
    
    final winnerScore = gameProvider.playerScores[winner.id] ?? 0;
    final totalWords = gameProvider.playerWords[winner.id]?.length ?? 0;
    
    final text = '''
🏆 ¡He ganado en LETRIXA! 🏆

Puntuación: $winnerScore puntos
Palabras encontradas: $totalWords

¿Quieres jugar? Descarga LETRIXA y desafíame!
''';
    
    await Share.share(text);
  }

  List<dynamic> _getSortedPlayers(GameProvider gameProvider) {
    return List.from(gameProvider.players)
      ..sort((a, b) {
        final scoreA = gameProvider.playerScores[a.id] ?? 0;
        final scoreB = gameProvider.playerScores[b.id] ?? 0;
        return scoreB.compareTo(scoreA);
      });
  }
  
  Color _getWordColor(int length) {
    if (length == 3) return AppColors.warning;
    if (length == 4) return AppColors.primary;
    if (length == 5) return AppColors.secondary;
    return AppColors.accent; // 6+
  }

  String? _findLongestWord(GameProvider gameProvider) {
    if (gameProvider.currentBoard == null) return null;
    
    final language = gameProvider.currentRoom?.language ?? GameLanguage.es;
    final allWords = GameService.findAllWords(gameProvider.currentBoard!, language);
    if (allWords.isEmpty) return null;
    
    // Ordenar por longitud descendente
    allWords.sort((a, b) => b.length.compareTo(a.length));
    return allWords.first;
  }

  @override
  Widget build(BuildContext context) {
    final gameProvider = context.watch<GameProvider>();
    final authProvider = context.watch<AuthProvider>();
    final l10n = AppLocalizations.of(context)!;
    
    // Asegurar que las palabras se carguen si no están cargadas
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final roomCode = gameProvider.currentRoom?.code;
      final currentRound = gameProvider.currentRound;
      if (roomCode != null && currentRound > 0) {
        // Cargar palabras de todas las rondas
        for (int round = 1; round <= currentRound; round++) {
          await gameProvider.loadPlayerWords(roomCode, round);
        }
        
        // Las estadísticas ya se guardaron en _endGame() del GameProvider
        // No es necesario guardarlas aquí de nuevo
      }
    });
    
    final sortedPlayers = _getSortedPlayers(gameProvider);
    final winner = sortedPlayers.isNotEmpty ? sortedPlayers.first : null;
    final longestWord = _findLongestWord(gameProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.secondary,
              AppColors.accent,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Título
                  Text(
                    '🎉 Partida Finalizada 🎉',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  
                  // Ganador destacado
                  if (winner != null) ...[
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accent.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            '🏆 GANADOR 🏆',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          AvatarWidget(
                            avatar: winner.avatar,
                            size: 100,
                            showBorder: true,
                            borderColor: AppColors.accent,
                            borderWidth: 4,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            winner.name,
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star, color: AppColors.warning, size: 24),
                              const SizedBox(width: 8),
                              Text(
                                '${gameProvider.playerScores[winner.id] ?? 0} puntos',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${gameProvider.playerWords[winner.id]?.length ?? 0} palabras encontradas',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                  
                  // Palabra más larga del tablero
                  if (longestWord != null && gameProvider.currentBoard != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Palabra más larga del tablero:',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.accent,
                                width: 2,
                              ),
                            ),
                            child: Text(
                              longestWord.toUpperCase(),
                              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.accent,
                                    letterSpacing: 2,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  // Tabla de resultados
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Clasificación Final',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                        ),
                        const SizedBox(height: 16),
                        ...sortedPlayers.asMap().entries.map((entry) {
                          final index = entry.key;
                          final player = entry.value;
                          final score = gameProvider.playerScores[player.id] ?? 0;
                          final words = gameProvider.playerWords[player.id] ?? [];
                          final isWinner = player.id == winner?.id;
                          final isCurrentPlayer = player.id == authProvider.playerId;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isWinner
                                  ? AppColors.accent.withOpacity(0.1)
                                  : isCurrentPlayer
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isWinner
                                    ? AppColors.accent
                                    : isCurrentPlayer
                                        ? AppColors.primary
                                        : Colors.grey.shade300,
                                width: isWinner || isCurrentPlayer ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Posición
                                Container(
                                  width: 50,
                                  alignment: Alignment.center,
                                  child: Text(
                                    _getRankEmoji(index + 1),
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: isWinner
                                              ? AppColors.accent
                                              : AppColors.textPrimary,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Avatar
                                AvatarWidget(
                                  avatar: player.avatar,
                                  size: 50,
                                  showBorder: true,
                                  borderColor: isWinner
                                      ? AppColors.accent
                                      : AppColors.primary,
                                  borderWidth: isWinner ? 3 : 2,
                                ),
                                const SizedBox(width: 12),
                                // Nombre y estadísticas
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              player.name,
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.textPrimary,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          if (isCurrentPlayer)
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'TÚ',
                                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                      color: Colors.white,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${words.length} palabras • $score pts',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Puntuación
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isWinner
                                        ? AppColors.accent
                                        : AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '$score',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Listado de palabras encontradas por jugador
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Palabras Encontradas',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                        ),
                        const SizedBox(height: 16),
                        ...sortedPlayers.map((player) {
                          final words = gameProvider.playerWords[player.id] ?? [];
                          final isCurrentPlayer = player.id == authProvider.playerId;
                          
                          // Mostrar siempre, incluso si está vacío (puede estar cargando)
                          // if (words.isEmpty) return const SizedBox.shrink();
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    AvatarWidget(
                                      avatar: player.avatar,
                                      size: 30,
                                      showBorder: true,
                                      borderColor: isCurrentPlayer ? AppColors.primary : AppColors.accent,
                                      borderWidth: 2,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        player.name,
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                      ),
                                    ),
                                    Text(
                                      '${words.length} palabras',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: words.map((word) {
                                    final wordScore = GameService.calculateScore(word);
                                    return Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getWordColor(word.length).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _getWordColor(word.length),
                                          width: 1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            word.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: _getWordColor(word.length),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '+$wordScore',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: _getWordColor(word.length).withOpacity(0.8),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Botones de acción
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _shareResults(context, gameProvider);
                          },
                          icon: const Icon(Icons.share),
                          label: const Text('Compartir'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white, width: 2),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            gameProvider.reset();
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/',
                              (route) => false,
                            );
                          },
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.backToHome),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
