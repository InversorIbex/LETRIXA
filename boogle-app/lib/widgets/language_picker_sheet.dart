import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_room.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import '../services/haptic_service.dart';

/// Modal bottom-sheet "molón" para elegir el idioma de juego.
///
/// Tema neón (teal/lime/purple). Incluye buscador en vivo, rejilla de
/// tarjetas (una por [GameLanguage]) con animación de entrada escalonada,
/// y un pie "¿Falta tu idioma? Pídelo" que registra la petición.
///
/// Devuelve el [GameLanguage] elegido (o `null` si se cierra sin elegir).
class LanguagePickerSheet extends StatefulWidget {
  final GameLanguage? current;

  const LanguagePickerSheet({super.key, this.current});

  /// Abre el selector y devuelve el idioma elegido (o `null`).
  static Future<GameLanguage?> show(
    BuildContext context, {
    GameLanguage? current,
  }) {
    return showModalBottomSheet<GameLanguage>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LanguagePickerSheet(current: current),
    );
  }

  @override
  State<LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<LanguagePickerSheet> {
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GameLanguage> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return GameLanguage.values;
    return GameLanguage.values.where((l) {
      return l.displayName.toLowerCase().contains(q) ||
          l.localeCode.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;
    final results = _filtered;

    return Container(
      height: size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Handle
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 16),
            // Cabecera
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.translate('chooseYourLanguage'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  _CircleButton(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Buscador
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                style: const TextStyle(color: Colors.white),
                cursorColor: AppColors.primary,
                decoration: InputDecoration(
                  hintText: l10n.translate('searchLanguagePlaceholder'),
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Rejilla
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  // 1.5 (antes 1.55) da unos px más de alto a cada tarjeta para
                  // que el contenido (bandera + nombre + línea de subtítulo
                  // reservada) no desborde en pantallas estrechas.
                  childAspectRatio: 1.5,
                ),
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final lang = results[index];
                  return _LanguageCard(
                    key: ValueKey(lang),
                    language: lang,
                    selected: lang == widget.current,
                    order: index,
                    onTap: () {
                      HapticService.light();
                      Navigator.of(context).pop(lang);
                    },
                  );
                },
              ),
            ),
            // Pie: pedir idioma
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showRequestDialog(context, l10n),
                  icon: const Icon(Icons.add_circle_outline_rounded,
                      color: AppColors.secondary),
                  label: Text(
                    l10n.translate('requestLanguageCta'),
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(
                      color: AppColors.secondary.withValues(alpha: 0.6),
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRequestDialog(
      BuildContext context, AppLocalizations l10n) async {
    final controller = TextEditingController();
    final requested = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            l10n.translate('requestLanguageTitle'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            cursorColor: AppColors.primary,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => Navigator.of(dialogContext).pop(v),
            decoration: InputDecoration(
              hintText: l10n.translate('requestLanguageHint'),
              hintStyle:
                  TextStyle(color: Colors.white.withValues(alpha: 0.4)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                l10n.translate('cancel'),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(l10n.translate('sendRequest')),
            ),
          ],
        );
      },
    );

    final value = requested?.trim() ?? '';
    if (value.isEmpty) return;

    await _saveRequest(value);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.translate('requestLanguageSent')),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveRequest(String language) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('requested_languages') ?? [];
    final normalized = language.toLowerCase();
    if (!existing.map((e) => e.toLowerCase()).contains(normalized)) {
      existing.add(language);
      await prefs.setStringList('requested_languages', existing);
    }
  }
}

/// Tarjeta de idioma con animación de entrada (fade + scale escalonado).
class _LanguageCard extends StatefulWidget {
  final GameLanguage language;
  final bool selected;
  final int order;
  final VoidCallback onTap;

  const _LanguageCard({
    super.key,
    required this.language,
    required this.selected,
    required this.order,
    required this.onTap,
  });

  @override
  State<_LanguageCard> createState() => _LanguageCardState();
}

class _LanguageCardState extends State<_LanguageCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    // Stagger: cada tarjeta entra ligeramente después que la anterior.
    final delay = Duration(milliseconds: 30 * widget.order);
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = widget.language;
    final selected = widget.selected;

    return ScaleTransition(
      scale: Tween<double>(begin: 0.8, end: 1.0).animate(_anim),
      child: FadeTransition(
        opacity: _controller,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: selected ? 1.04 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? AppColors.accent
                      : Colors.white.withValues(alpha: 0.08),
                  width: selected ? 2.5 : 1.5,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Bandera centrada con caja de altura fija para que
                        // todas queden alineadas pese a emojis de distinto alto.
                        SizedBox(
                          height: 38,
                          child: Center(
                            child: Text(
                              lang.flag,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 32, height: 1),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          lang.displayName,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Reservamos siempre la línea del subtítulo para que la
                        // altura del contenido sea idéntica en todas las
                        // tarjetas (multi-región o no) y las banderas se alineen.
                        SizedBox(
                          height: 13,
                          child: lang.isMultiRegion
                              ? Text(
                                  l10n.translate('languageMultiRegion'),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                  if (selected)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.accent,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
