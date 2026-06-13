// screens/bot_config_screen.dart
// Configuración de la partida vs BOT: tamaño de tablero (4/5/6), nº de rondas
// (1/2/3) y minutos por ronda (1/2/3). Recibe el BotPlayer por argumentos y
// lanza la partida (/bot-game) con la configuración elegida.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bot_player.dart';
import '../providers/auth_provider.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class BotConfigScreen extends StatefulWidget {
  const BotConfigScreen({super.key, required this.bot});

  final BotPlayer bot;

  @override
  State<BotConfigScreen> createState() => _BotConfigScreenState();
}

class _BotConfigScreenState extends State<BotConfigScreen> {
  int _boardSize = 4;
  int _rounds = 1;
  int _minutes = 2;

  void _play() {
    Navigator.pushReplacementNamed(context, '/bot-game', arguments: {
      'bot': widget.bot,
      'boardSize': _boardSize,
      'rounds': _rounds,
      'seconds': _minutes * 60,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final language = auth.language ?? auth.getLanguageOrDetect();

    return Scaffold(
      body: Container(
        decoration:
            BoxDecoration(gradient: AppColors.primaryGradientFor(context)),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    Expanded(
                      child: Text(
                        widget.bot.localizedName(language),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    // Avatar grande
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          widget.bot.avatarAsset,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 120,
                            height: 120,
                            color: Colors.white.withValues(alpha: 0.15),
                            child: const Icon(Icons.smart_toy_rounded,
                                color: Colors.white, size: 56),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildSelector(
                      label: l10n.translate('boardSize'),
                      options: const [4, 5, 6],
                      value: _boardSize,
                      labelFor: (v) => '$v×$v',
                      onSelect: (v) => setState(() => _boardSize = v),
                    ),
                    const SizedBox(height: 20),
                    _buildSelector(
                      label: l10n.translate('botRounds'),
                      options: const [1, 2, 3],
                      value: _rounds,
                      labelFor: (v) => '$v',
                      onSelect: (v) => setState(() => _rounds = v),
                    ),
                    const SizedBox(height: 20),
                    _buildSelector(
                      label: l10n.translate('botMinutes'),
                      options: const [1, 2, 3],
                      value: _minutes,
                      labelFor: (v) => '$v min',
                      onSelect: (v) => setState(() => _minutes = v),
                    ),
                  ],
                ),
              ),
              // Botón jugar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton.icon(
                    onPressed: _play,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      l10n.translate('botPlay'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: const Color(0xFF0F172A),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelector({
    required String label,
    required List<int> options,
    required int value,
    required String Function(int) labelFor,
    required ValueChanged<int> onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: options.map((opt) {
            final selected = opt == value;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => onSelect(opt),
                  child: Container(
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: selected
                            ? AppColors.primary
                            : Colors.white.withValues(alpha: 0.25),
                        width: 2,
                      ),
                    ),
                    child: Text(
                      labelFor(opt),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
