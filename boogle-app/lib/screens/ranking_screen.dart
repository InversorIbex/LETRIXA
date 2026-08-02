// screens/ranking_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ranking_service.dart';
import '../services/score_sync_service.dart';
import '../services/custom_league_service.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';
import '../widgets/language_picker_sheet.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});

  @override
  State<RankingScreen> createState() => RankingScreenState();
}

class RankingScreenState extends State<RankingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  RankingResult? _globalData;
  RankingResult? _dailyData;
  RankingResult? _leagueData;
  ActiveSeason?  _activeSeason;

  bool _loadingGlobal = false;
  bool _loadingDaily  = false;
  bool _loadingLeague = false;

  String? _playerId;
  String  _language = 'es';

  /// `true` cuando el usuario elige un idioma desde el selector de esta
  /// pantalla. Mientras lo esté, `refresh()` NO sobreescribe `_language` con
  /// el idioma del perfil, para que la selección manual de ranking persista.
  /// Se resetea si el idioma del perfil cambia (el perfil tiene prioridad).
  bool _languageManuallySelected = false;

  /// Último idioma de perfil visto, para detectar cambios hechos en Perfil.
  String? _lastProfileLang;

  /// La tabla de umbrales de liga arranca plegada (11 ligas ocupan media
  /// pantalla y empujaban la clasificación fuera de la vista).
  bool _thresholdsExpanded = false;


  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _tabs.addListener(() {
      if (!_tabs.indexIsChanging) {
        _loadCurrentTab();
        // Rebuild para mostrar/ocultar el selector de idioma según el tab:
        // en "Mi Liga" no aplica (siempre es tu liga de tu idioma).
        if (mounted) setState(() {});
      }
    });
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    _playerId = prefs.getString('player_id');
    _language = prefs.getString('player_language') ?? 'es';
    _lastProfileLang = _language;
    debugPrint('🏆 RankingScreen _playerId=$_playerId, lang=$_language');

    // Sincronizar puntuaciones pendientes antes de cargar rankings
    if (_playerId != null && _playerId!.isNotEmpty) {
      unawaited(ScoreSyncService.syncDailyIfNeeded(
        playerId: _playerId!,
        language: _language,
      ));
    }

    // Cargar temporada activa para mostrar countdown
    final season = await RankingService.fetchActiveSeason();
    if (mounted) setState(() => _activeSeason = season);

    _loadCurrentTab();
  }

  void _loadCurrentTab() {
    switch (_tabs.index) {
      case 0: _loadGlobal();  break;
      case 1: _loadDaily();   break;
      case 2: _loadLeague();  break;
    }
  }

  // Los tres cargadores empiezan con un setState "estoy cargando", y se llaman
  // desde `_init`/`refresh` DESPUÉS de varios await (temporada activa, envío de
  // pendientes). Si el jugador sale de la pantalla en ese hueco, el State ya no
  // tiene elemento y ese primer setState peta con "Null check operator used on
  // a null value". De ahí el `!mounted` en la guarda de entrada.
  Future<void> _loadGlobal() async {
    if (_loadingGlobal || !mounted) return;
    setState(() => _loadingGlobal = true);
    final result = await RankingService.fetchGlobal(
      language: _language,
      playerId: _playerId,
    );
    debugPrint('🏆 global[$_language] → ${result?.entries.length ?? 'null'} entradas');
    if (mounted) setState(() { _globalData = result; _loadingGlobal = false; });
  }

  Future<void> _loadDaily() async {
    if (_loadingDaily || !mounted) return;
    setState(() => _loadingDaily = true);
    final result = await RankingService.fetchDaily(
      language: _language,
      playerId: _playerId,
    );
    debugPrint('🏆 daily[$_language] → ${result?.entries.length ?? 'null'} entradas');
    if (mounted) setState(() { _dailyData = result; _loadingDaily = false; });
  }

  Future<void> _loadLeague() async {
    if (_loadingLeague || _playerId == null || !mounted) return;
    setState(() => _loadingLeague = true);
    final result = await RankingService.fetchLeague(
      playerId: _playerId!,
      language: _language,
    );
    if (mounted) setState(() { _leagueData = result; _loadingLeague = false; });
  }

  /// Recarga datos del tab actual cuando la pestaña se hace visible.
  ///
  /// Relee `player_language` (y `player_id`) de SharedPreferences por si el
  /// usuario cambió el idioma en Perfil: la pantalla vive dentro de un
  /// IndexedStack y se mantiene viva, así que `_language` se quedaba con el
  /// valor leído en `_init()` y los rankings seguían consultando el idioma
  /// antiguo. Si cambió, invalidamos la caché de los tres tabs para que se
  /// recarguen con el idioma nuevo.
  Future<void> refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final profileLang = prefs.getString('player_language') ?? 'es';
    final newPlayerId = prefs.getString('player_id');

    // Si el idioma del perfil cambió desde la última vez, el perfil manda:
    // se descarta cualquier override manual hecho en el selector del ranking.
    if (_lastProfileLang != null && profileLang != _lastProfileLang) {
      _languageManuallySelected = false;
    }
    _lastProfileLang = profileLang;

    // Si el usuario no ha forzado un idioma en el selector de esta pantalla,
    // el ranking sigue el idioma del perfil (que pudo cambiar en Perfil).
    final newLang = _languageManuallySelected ? _language : profileLang;

    if (newLang != _language || newPlayerId != _playerId) {
      debugPrint('🏆 RankingScreen idioma: $_language → $newLang');
      _language = newLang;
      _playerId = newPlayerId;
      if (mounted) {
        setState(() {
          _globalData = null;
          _dailyData = null;
          _leagueData = null;
        });
      } else {
        _globalData = null;
        _dailyData = null;
        _leagueData = null;
      }
    }

    // Antes de recargar, subir lo que hubiera quedado pendiente por un fallo de
    // red: si no, el jugador ve un ranking sin sus últimas partidas y piensa
    // que no cuentan. No hace nada si no hay pendientes.
    if (_playerId != null && _playerId!.isNotEmpty) {
      await ScoreSyncService.flushPending(
        playerId: _playerId!,
        language: _language,
      );
    }

    _loadCurrentTab();
  }

  /// [GameLanguage] correspondiente al idioma de ranking actual (`_language`).
  /// Tolera tanto el nombre del enum ('enUS') como el código de locale
  /// ('en_US') por compatibilidad. Cae a español si no reconoce el valor.
  GameLanguage get _currentLanguage {
    for (final l in GameLanguage.values) {
      if (l.name == _language) return l;
    }
    final norm = _language.replaceAll('-', '_');
    for (final l in GameLanguage.values) {
      if (l.localeCode == norm) return l;
    }
    return GameLanguage.es;
  }

  /// Abre el selector de idioma para VER el ranking de otro idioma sin cambiar
  /// el idioma de juego del perfil. Invalida la caché de los tres tabs y
  /// recarga el visible con el idioma elegido.
  Future<void> _openLanguagePicker() async {
    final picked = await LanguagePickerSheet.show(context, current: _currentLanguage);
    if (picked == null || !mounted) return;
    if (picked.name == _language) return;
    setState(() {
      _language = picked.name;
      _languageManuallySelected = true;
      _globalData = null;
      _dailyData = null;
      _leagueData = null;
    });
    _loadCurrentTab();
  }

  // ── Liga personalizada ─────────────────────────────────────────────────────

  Future<void> _openCustomLeagueSheet() async {
    final l10n = AppLocalizations.of(context);
    final auth = context.read<AuthProvider>();
    final isPremium = auth.isPremium;
    final myPlayerId = auth.playerId;

    // Pre-cargar las ligas del jugador para mostrarlas en el sheet
    final myLeagues = (myPlayerId != null && myPlayerId.isNotEmpty)
        ? await CustomLeagueService.listMine(myPlayerId)
        : <CustomLeague>[];

    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(left: 140),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.translate('clCustomLeagueTitle'),
                style: const TextStyle(
                  color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.translate('clCustomLeagueDesc'),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
              ),
              const SizedBox(height: 18),
              _sheetButton(
                icon: Icons.add_circle,
                label: isPremium
                    ? l10n.translate('clCreateLeague')
                    : l10n.translate('clCreateLeaguePremiumOnly'),
                color: AppColors.primary,
                enabled: isPremium,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showCreateLeagueDialog();
                },
              ),
              const SizedBox(height: 10),
              _sheetButton(
                icon: Icons.login_rounded,
                label: l10n.translate('clJoinWithCode'),
                color: AppColors.accent,
                enabled: true,
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _showJoinLeagueDialog();
                },
              ),
              if (myLeagues.isNotEmpty) ...[
                const SizedBox(height: 22),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    l10n.translate('clMyLeagues'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ...myLeagues.map((l) => _myLeagueRow(sheetCtx, l)),
              ],
              if (!isPremium) ...[
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    Navigator.pushNamed(context, '/premium');
                  },
                  icon: const Icon(Icons.workspace_premium, color: Colors.amber),
                  label: Text(
                    l10n.translate('clGoPremium'),
                    style: const TextStyle(color: Colors.amber),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _myLeagueRow(BuildContext sheetCtx, CustomLeague l) {
    final l10n = AppLocalizations.of(context);
    final daysLeft = l.daysRemaining;
    final subtitle = l.isFinished
        ? l10n.translate('clFinished')
        : (daysLeft >= 0
            ? '${l10n.translate('clDaysLeft').replaceAll('{days}', '$daysLeft')} · ${l.code}'
            : '${l10n.translate('clPendingClose')} · ${l.code}');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          l.isFinished ? Icons.flag : Icons.shield_moon,
          color: l.isFinished ? Colors.grey : AppColors.primary,
        ),
        title: Text(
          l.name,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: () {
          Navigator.pop(sheetCtx);
          Navigator.pushNamed(context, '/custom-league', arguments: l.code);
        },
      ),
    );
  }

  Widget _sheetButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: enabled ? onTap : null,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _showCreateLeagueDialog() async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController();
    int durationDays = 14;

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setSt) => AlertDialog(
          title: Text(l10n.translate('clCreateLeague')),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                maxLength: 40,
                decoration: InputDecoration(
                  labelText: l10n.translate('clLeagueNameLabel'),
                  hintText: l10n.translate('clLeagueNameHint'),
                ),
              ),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: Text(l10n.translate('clDurationLabel'))),
              Wrap(
                spacing: 8,
                children: [7, 14, 30].map((d) {
                  final selected = durationDays == d;
                  return ChoiceChip(
                    label: Text(l10n.translate('clDaysShort').replaceAll('{days}', '$d')),
                    selected: selected,
                    onSelected: (_) => setSt(() => durationDays = d),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.translate('cancel')),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.length < 3) return;
                try {
                  final code = await CustomLeagueService.create(
                    name: name,
                    language: _language,
                    durationDays: durationDays,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx, true);
                  _showLeagueCreatedDialog(code, name);
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text('${l10n.translate('clCreateError')}: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              child: Text(l10n.translate('clCreate')),
            ),
          ],
        ),
      ),
    );
    if (created == true && mounted) _loadCurrentTab();
  }

  void _showLeagueCreatedDialog(String code, String name) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.translate('clLeagueCreated')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text('${l10n.translate('clInviteCode')}:'),
            const SizedBox(height: 8),
            SelectableText(
              code,
              style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.translate('clShareWithFriends'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.translate('close')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/custom-league', arguments: code);
            },
            child: Text(l10n.translate('clViewLeague')),
          ),
        ],
      ),
    );
  }

  Future<void> _showJoinLeagueDialog() async {
    final l10n = AppLocalizations.of(context);
    final codeCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.translate('clJoinLeagueTitle')),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: TextField(
          controller: codeCtrl,
          maxLength: 6,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.translate('clInviteCode'),
            hintText: l10n.translate('clCodeHint'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.translate('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = codeCtrl.text.trim().toUpperCase();
              if (code.length != 6) return;
              try {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final league = await CustomLeagueService.join(code);
                if (!ctx.mounted) return;
                Navigator.pop(ctx, true);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(l10n.translate('clJoined').replaceAll('{name}', league.name)),
                    backgroundColor: AppColors.success,
                  ),
                );
                navigator.pushNamed('/custom-league', arguments: league.code);
              } catch (e) {
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text('${l10n.translate('clJoinError')}: $e'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: Text(l10n.translate('clJoin')),
          ),
        ],
      ),
    );
    if (ok == true && mounted) _loadCurrentTab();
  }

  String _leagueName(int league) {
    if (league <= 0) return '';
    return AppLocalizations.of(context).translate(RankingService.leagueKey(league));
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(l10n),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildRankingTab(loading: _loadingGlobal, result: _globalData,
                      type: 'global', onRefresh: _loadGlobal, l10n: l10n),
                  _buildRankingTab(loading: _loadingDaily,  result: _dailyData,
                      type: 'daily',  onRefresh: _loadDaily, l10n: l10n),
                  _buildRankingTab(loading: _loadingLeague, result: _leagueData,
                      type: 'league', onRefresh: _loadLeague, l10n: l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header + TabBar ────────────────────────────────────────────────────────

  Widget _buildHeader(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.translate('rankingsTitle'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              // Selector de idioma del ranking (banderas). Permite ver el
              // ranking de cualquier idioma sin cambiar el idioma de juego.
              // NO se muestra en "Mi Liga" (tab 2): esa pestaña siempre es la
              // liga del jugador en SU idioma, así que el servidor ignora el
              // idioma seleccionado y el chip no tendría ningún efecto.
              if (_tabs.index != 2) ...[
                _buildLanguageChip(),
                const SizedBox(width: 8),
              ],
              // Liga personalizada — entry point discreto a la derecha del título.
              // No molesta visualmente y deja claro que es una feature aparte.
              Material(
                color: Colors.white.withValues(alpha: 0.08),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _openCustomLeagueSheet,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.groups_rounded,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: TabBar(
              controller: _tabs,
              indicator: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white.withValues(alpha: 0.5),
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              tabs: [
                Tab(text: l10n.translate('rankingsGlobal')),
                // La clave se llama `...7d` de cuando el ranking era una
                // ventana de 7 días (045 lo pasó a acumulado de temporada). El
                // texto traducido es "Reto diario" en los 12 idiomas; se
                // conserva el nombre de la clave para no romper nada.
                Tab(text: l10n.translate('rankingsDaily7d')),
                Tab(text: l10n.translate('rankingsMyLeague')),
              ],
            ),
          ),
          if (_activeSeason != null) _buildSeasonCountdown(_activeSeason!),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildLanguageChip() {
    final lang = _currentLanguage;
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _openLanguagePicker,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(lang.flag, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_drop_down_rounded,
                color: Colors.white.withValues(alpha: 0.8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeasonCountdown(ActiveSeason season) {
    final l10n = AppLocalizations.of(context);
    final daysLeft = season.daysRemaining;
    final isUrgent = daysLeft <= 7;
    final color = isUrgent ? Colors.amber : Colors.white.withValues(alpha: 0.7);
    final label = daysLeft < 0
        ? '${season.name} · ${l10n.translate('clClosing')}'
        : daysLeft == 0
            ? '${season.name} · ${l10n.translate('clEndsToday')}'
            : '${season.name} · ${l10n.translate('clDaysLeft').replaceAll('{days}', '$daysLeft')}';

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isUrgent ? FontWeight.w700 : FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab genérico ───────────────────────────────────────────────────────────

  Widget _buildRankingTab({
    required bool loading,
    required RankingResult? result,
    required String type,
    required VoidCallback onRefresh,
    required AppLocalizations l10n,
  }) {
    if (loading && result == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (result == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded,
                color: Colors.white.withValues(alpha: 0.3), size: 48),
            const SizedBox(height: 12),
            Text(
              l10n.translate('rankingsLoadError'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: onRefresh,
              child: Text(l10n.translate('rankingsRetry')),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      child: CustomScrollView(
        slivers: [
          if (result.myRank != null || result.myLeaguePosition != null)
            SliverToBoxAdapter(child: _buildMyPositionCard(result, type, l10n)),

          // Reto diario: resumen de temporada del jugador + qué se juega aquí.
          if (type == 'daily')
            SliverToBoxAdapter(
                child: _buildChallengeSeasonCard(result.myRank, l10n)),

          if (type == 'league' && result.myLeague != null)
            SliverToBoxAdapter(
                child: _buildLeagueHeader(_effectiveLeague(result), l10n)),

          // Leyenda de puntos necesarios para cada liga (solo en la pestaña Liga)
          if (type == 'league')
            SliverToBoxAdapter(child: _buildLeagueThresholds(l10n)),

          if (result.entries.isEmpty)
            // SliverToBoxAdapter (no SliverFillRemaining): toma el alto NATURAL
            // del mensaje y se desplaza con el resto. Al expandir "ELO por nivel"
            // no hay espacio que aplaste el contenido → nunca desborda.
            SliverToBoxAdapter(
              child: Padding(
                // Horizontal: el texto se ajusta (idiomas largos). Superior:
                // aire tras el desplegable. Inferior: separación del anuncio.
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 120),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      type == 'league' && result.myLeague == null
                          ? Icons.emoji_events_outlined
                          : Icons.people_outline_rounded,
                      color: Colors.white.withValues(alpha: 0.3),
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      type == 'league' && result.myLeague == null
                          ? l10n.translate('rankingsNoData')
                          : type == 'daily'
                              ? l10n.translate('rankingsNoDailyYet')
                              : l10n.translate('rankingsNoPlayersYet'),
                      style:
                          TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _buildEntryRow(result.entries[i], type, l10n),
                  childCount: result.entries.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ── Tarjeta "Tu posición" ──────────────────────────────────────────────────

  /// Nivel efectivo del jugador calculado desde el ELO (fuente de verdad), no
  /// desde `current_league` de BD —que puede quedar en 1 (Iniciado) aunque el
  /// ELO 1000 sea Bronce—. Sin ELO (jugador nuevo) empieza en Bronce, no en
  /// Iniciado. Se usa tanto en la tarjeta de posición como en el encabezado.
  int _effectiveLeague(RankingResult result) {
    return (result.myRank?.elo != null
            ? RankingService.leagueFromElo(result.myRank!.elo!)
            : (result.myRank?.leagueLevel ??
                result.myLeague ??
                RankingService.startingLeague))
        .clamp(0, RankingService.leagueColors.length - 1);
  }

  Widget _buildMyPositionCard(RankingResult result, String type, AppLocalizations l10n) {
    final rank   = result.myLeaguePosition ?? result.myRank?.rank;
    // En "Mi Liga" la Edge Function no rellena my_rank.score, así que cae a 0.
    // Recuperamos la puntuación de temporada de la propia fila del jugador
    // dentro de la lista (posición = myLeaguePosition).
    var score = result.myRank?.score ?? 0;
    if (score == 0 && result.myLeaguePosition != null) {
      final idx = result.myLeaguePosition! - 1;
      if (idx >= 0 && idx < result.entries.length) {
        score = result.entries[idx].score;
      }
    }
    final int league = _effectiveLeague(result);
    final leagueColor = Color(RankingService.leagueColors[league]);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            leagueColor.withValues(alpha: 0.25),
            Colors.white.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: leagueColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: leagueColor.withValues(alpha: 0.2),
              border: Border.all(color: leagueColor.withValues(alpha: 0.6)),
            ),
            alignment: Alignment.center,
            child: Text(
              _leagueEmoji(league),
              style: const TextStyle(fontSize: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.translate('rankingsYourPosition'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
                Text(
                  rank != null ? '#$rank' : l10n.translate('rankingsNoPosition'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _leagueName(league),
                style: TextStyle(
                  color: leagueColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                type == 'league'
                    ? 'ELO $score'
                    : type == 'daily'
                        ? '$score ${l10n.translate('rankingsPtsChallenge')}'
                        : '$score ${l10n.translate('rankingsPtsSeason')}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Reto diario: resumen de la temporada ───────────────────────────────────

  /// Tarjeta del ranking del reto: explica que los puntos se ACUMULAN durante
  /// la temporada (antes era una ventana de 7 días y la puntuación bajaba sola)
  /// y enseña las tres cifras que el jugador puede mover: retos completados,
  /// mejor reto y perfectos al primer intento.
  Widget _buildChallengeSeasonCard(MyRankData? mine, AppLocalizations l10n) {
    final days    = mine?.daysPlayed ?? 0;
    final best    = mine?.bestPts ?? 0;
    final perfect = mine?.perfectDays ?? 0;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withValues(alpha: 0.22),
            AppColors.primary.withValues(alpha: 0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏅', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.translate('rankingsChallengeSeasonInfo'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _challengeStat('📅', '$days',
                  l10n.translate('rankingsChallengeDays'))),
              Expanded(child: _challengeStat('⭐', '$best',
                  l10n.translate('rankingsChallengeBest'))),
              Expanded(child: _challengeStat('🎯', '$perfect',
                  l10n.translate('rankingsChallengePerfect'))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _challengeStat(String emoji, String value, String label) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontSize: 10,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ── Cabecera de liga ───────────────────────────────────────────────────────

  Widget _buildLeagueHeader(int league, AppLocalizations l10n) {
    final idx   = league.clamp(0, RankingService.leagueColors.length - 1);
    final color = Color(RankingService.leagueColors[idx]);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          Text(_leagueEmoji(idx), style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Text(
            '${l10n.translate('leagueLabel')} ${_leagueName(idx)}',
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            l10n.translate('rankingsActiveSeason'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ── Leyenda de umbrales de liga ────────────────────────────────────────────

  /// Tarjeta con el ELO necesario para cada liga (de Leyenda a Iniciado). Los
  /// umbrales viven en RankingService y coinciden con `elo_to_league` (038).
  ///
  /// Empieza PLEGADA: son 11 ligas y desplegadas empujaban la clasificación
  /// fuera de la pantalla, que es justo lo que el jugador ha venido a ver.
  Widget _buildLeagueThresholds(AppLocalizations l10n) {
    // De la liga más alta (Leyenda) a la más baja (Iniciado).
    final indices = List<int>.generate(
        RankingService.leagueCount, (i) => RankingService.leagueCount - i);

    String fmt(int n) => n
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () =>
                setState(() => _thresholdsExpanded = !_thresholdsExpanded),
            child: Row(
              children: [
                Icon(Icons.military_tech_rounded,
                    size: 16, color: Colors.white.withValues(alpha: 0.7)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.translate('rankingsLeagueThresholdsTitle'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  _thresholdsExpanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ],
            ),
          ),
          if (_thresholdsExpanded) ...[
          const SizedBox(height: 10),
          ...indices.map((i) {
            final color = Color(RankingService.leagueColors[i]);
            final min = RankingService.leagueThresholds[i];
            final next = i < RankingService.leagueCount
                ? RankingService.leagueThresholds[i + 1]
                : null;
            final range = next != null
                ? '${fmt(min)} – ${fmt(next - 1)}'
                : '${fmt(min)}+';
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Text(_leagueEmoji(i), style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _leagueName(i),
                      style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    // Son tramos de ELO, no de puntos (migración 036).
                    'ELO $range',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }),
          ],
        ],
      ),
    );
  }

  // ── Fila de un jugador ─────────────────────────────────────────────────────

  Widget _buildEntryRow(RankingEntry entry, String type, AppLocalizations l10n) {
    final isMe = entry.displayName ==
        (context.read<AuthProvider>().displayName ?? '');

    final leagueIdx   = entry.leagueLevel.clamp(0, RankingService.leagueColors.length - 1);
    final leagueColor = Color(RankingService.leagueColors[leagueIdx]);

    String? medal;
    if (entry.rank == 1) {
      medal = '🥇';
    } else if (entry.rank == 2) {
      medal = '🥈';
    } else if (entry.rank == 3) {
      medal = '🥉';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isMe
              ? Colors.white.withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(
              medal ?? '#${entry.rank}',
              style: TextStyle(
                fontSize: medal != null ? 18 : 13,
                fontWeight: FontWeight.w700,
                color: Colors.white.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 8, height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: leagueColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              entry.displayName,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.white.withValues(alpha: 0.85),
                fontSize: 14,
                fontWeight: isMe ? FontWeight.w700 : FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                // Cada ranking mide otra cosa: la liga es ELO; el global y el
                // diario son PUNTOS (y decir "ELO 352" de unos puntos del reto
                // diario es simplemente mentira).
                type == 'league'
                    ? 'ELO ${entry.score}'
                    : '${entry.score} ${l10n.translate('points').toLowerCase()}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // En el reto, debajo de los puntos van los días jugados: es lo
              // que explica la diferencia entre dos jugadores (el intento del
              // día ya no significa nada en un acumulado de temporada).
              if (type == 'daily' && (entry.daysPlayed ?? 0) > 0)
                Text(
                  '${entry.daysPlayed} ${l10n.translate('rankingsChallengeDays')}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4),
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _leagueEmoji(int league) =>
      RankingService.leagueEmojis[league.clamp(0, RankingService.leagueCount)];
}
