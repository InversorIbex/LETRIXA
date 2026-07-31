// providers/game_provider.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/game_room.dart';
import '../models/player.dart';
import '../services/game_service.dart';
import '../services/stats_service.dart';
import '../services/dictionary_service.dart';
import '../services/audio_service.dart';
import '../utils/constants.dart';
import '../utils/elo_estimator.dart';
import '../services/game_limit_service.dart';
import '../services/matchmaking_service.dart';
import '../services/reconnection_service.dart';

class GameProvider with ChangeNotifier {
  GameRoom? _currentRoom;
  List<Player> _players = [];
  int _currentRound = 0;
  List<List<String>>? _currentBoard;
  int _boardSize = 4;
  int _timeRemaining = 60;
  bool _isGameActive = false;
  bool _isTimerRunning = false;
  bool _isRoundBreak = false;
  bool _isGameFinished = false;
  String? _currentPlayerId;
  String? _roomCode;
  String? _currentWord;
  final Map<String, List<String>> _playerWords = {};
  final Map<String, int> _playerScores = {};
  final Map<String, List<String>> _totalPlayerWords = {};
  final List<String> _foundWords = [];
  final List<Map<String, int>> _currentPath = [];
  final Set<String> _visitedCells = {};
  StreamSubscription? _playersSubscription;
  StreamSubscription? _roomSubscription;
  Timer? _playersRefreshTimer;
  Timer? _gameTimer;
  Timer? _opponentSyncTimer;
  RealtimeChannel? _roundsChannel;

  /// Palabras que no se pudieron subir a BD (corte de conexión). Se reintentan
  /// en cada sondeo del marcador, al reconectar y antes de cerrar la partida;
  /// sin esto no contarían en la puntuación que el servidor recalcula desde
  /// player_words.
  final List<Map<String, dynamic>> _pendingWords = [];

  /// La sala viene del emparejamiento contra desconocidos ⇒ la partida puntúa
  /// para la Liga (ELO). Las salas privadas (código/QR con amigos) no.
  bool _isRankedMatch = false;
  MatchEloResult? _rankedEloResult;

  /// El [_rankedEloResult] actual es una ESTIMACIÓN en cliente (mostrada al
  /// instante al terminar), aún no confirmada por el servidor. Pasa a `false`
  /// cuando llega el valor real y lo reemplaza.
  bool _rankedEloIsEstimate = false;

  /// ELO y nº de partidas del jugador local al EMPEZAR la partida puntuable, y
  /// ELO del rival. Se capturan al enganchar la sala para poder estimar el
  /// resultado sin una llamada de red al terminar. Ver [EloEstimator].
  int? _myEloBefore;
  int _myMatchesBefore = 0;
  int _opponentEloBefore = 1000;

  /// El reporte de ELO no llegó al servidor (sin conexión) y quedó encolado para
  /// reintentarse. Lo consume la pantalla de resultados para avisar al jugador.
  bool _rankedReportPending = false;

  // Getters
  GameRoom? get currentRoom => _currentRoom;
  List<Player> get players => _players;
  int get currentRound => _currentRound;
  List<List<String>>? get currentBoard => _currentBoard;
  int get boardSize => _boardSize;
  int get timeRemaining => _timeRemaining;
  bool get isGameActive => _isGameActive;
  bool get isTimerRunning => _isTimerRunning;
  bool get isRoundBreak => _isRoundBreak;
  bool get isGameFinished => _isGameFinished;
  Map<String, List<String>> get playerWords => _playerWords;
  Map<String, int> get playerScores => _playerScores;
  String? get roomCode => _roomCode;
  List<String> get foundWords => _foundWords;
  List<Map<String, int>> get currentPath => _currentPath;
  Set<String> get visitedCells => _visitedCells;
  String? get currentWord => _currentWord;

  /// `true` si la partida en curso puntúa para la Liga (emparejamiento).
  bool get isRankedMatch => _isRankedMatch;

  /// ELO resultante de la partida, una vez registrada en servidor. Null mientras
  /// no haya terminado (o si la sala no era puntuable).
  MatchEloResult? get rankedEloResult => _rankedEloResult;
  bool get rankedReportPending => _rankedReportPending;

  /// `true` mientras el ELO mostrado sea la estimación en cliente y no el valor
  /// confirmado por el servidor.
  bool get rankedEloIsEstimate => _rankedEloIsEstimate;

  /// Players enriched with scores and total words (use for results screen)
  List<Player> get playersWithScores {
    return _players.map((p) => p.copyWith(
      score: _playerScores[p.id] ?? 0,
      wordsFound: List<String>.from(_totalPlayerWords[p.id] ?? []),
    )).toList();
  }

  /// Verifica si el usuario es el host
  bool get isHost {
    if (_currentRoom == null || _currentPlayerId == null) return false;
    return _currentRoom!.hostId == _currentPlayerId;
  }

  final _supabase = Supabase.instance.client;

  /// Limpia los flags y datos en memoria de una partida anterior.
  /// Necesario al crear/unirse a una sala nueva para evitar que estados como
  /// `_isGameFinished` o `_isRoundBreak` persistan y disparen navegación
  /// errónea (p.ej. ir directo a /results) en la siguiente partida.
  /// No toca `_currentRoom`, `_currentPlayerId`, `_players` ni `_roomCode`
  /// porque esos los configuran createRoom/joinRoom.
  void _resetGameSessionState() {
    _gameTimer?.cancel();
    _stopOpponentSync();
    _isTimerRunning = false;
    _isGameActive = false;
    _isGameFinished = false;
    _isRoundBreak = false;
    _currentRound = 0;
    _currentBoard = null;
    _timeRemaining = 60;
    _playerWords.clear();
    _playerScores.clear();
    _totalPlayerWords.clear();
    _foundWords.clear();
    _currentPath.clear();
    _visitedCells.clear();
    _currentWord = null;
    // Una sala privada (código/QR) NO puntúa: si venimos de una partida de
    // emparejamiento, hay que olvidar la marca o la siguiente heredaría el ELO.
    _isRankedMatch = false;
    _rankedEloResult = null;
    _rankedEloIsEstimate = false;
    _rankedReportPending = false;
    _myEloBefore = null;
    _myMatchesBefore = 0;
    _opponentEloBefore = 1000;
  }

  /// Limpia partidas antiguas o terminadas (más de 1 hora)
  Future<void> _cleanupOldRooms() async {
    try {
      final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1)).toIso8601String();
      await _supabase.from('game_rooms').delete().eq('status', 'finished');
      await _supabase.from('game_rooms').delete().lt('created_at', oneHourAgo);
      debugPrint('✅ Limpieza de partidas antiguas completada');
    } catch (e) {
      debugPrint('❌ Error al limpiar partidas antiguas: $e');
    }
  }

  /// Rondas configuradas para la sala actual, con fallback a la constante
  /// histórica si todavía no hay sala cargada.
  int get totalRounds => _currentRoom?.totalRounds ?? GameConfig.maxRounds;

  /// Crea una nueva sala de juego
  Future<String> createRoom(
    String hostName,
    String hostAvatar,
    int boardSize,
    String hostId, {
    GameLanguage language = GameLanguage.enGB,
    bool isPremium = false,
    int totalRounds = 5,
    int? maxPlayersOverride,
  }) async {
    // Defensa: nunca persistir fuera del rango aceptado por el CHECK del DB.
    final int safeRounds = totalRounds.clamp(1, 5);
    if (!isPremium) {
      final canCreate = await GameLimitService.canCreateGame(hostId, isPremium);
      if (!canCreate) throw const GameLimitExceededException();
    }

    unawaited(_cleanupOldRooms());

    // Limpia cualquier resto de partida anterior antes de empezar la nueva.
    _resetGameSessionState();

    _boardSize = boardSize;
    _currentPlayerId = hostId;

    String roomCode = _generateRoomCode();
    int attempts = 0;
    const maxAttempts = 10;

    while (attempts < maxAttempts) {
      try {
        final existing = await _supabase
            .from('game_rooms').select('code').eq('code', roomCode).maybeSingle();
        if (existing == null) break;
        roomCode = _generateRoomCode();
        attempts++;
        if (attempts >= maxAttempts) {
          throw Exception('No se pudo generar un código único después de $maxAttempts intentos');
        }
      } catch (e) {
        if (e.toString().contains('23505') || e.toString().contains('duplicate')) {
          roomCode = _generateRoomCode();
          attempts++;
          if (attempts >= maxAttempts) {
            throw Exception('No se pudo generar un código único después de $maxAttempts intentos');
          }
          continue;
        }
        rethrow;
      }
    }

    // Capacidad: 10 si el host es premium, 4 si free. El 1v1 con un amigo la
    // fija a 2 (maxPlayersOverride) para que la sala sea privada de dos.
    final maxPlayers = maxPlayersOverride ?? (isPremium ? 10 : 4);

    _currentRoom = GameRoom(
      code: roomCode, hostId: hostId, boardSize: boardSize,
      language: language, status: RoomStatus.waiting,
      maxPlayers: maxPlayers,
      totalRounds: safeRounds,
    );
    _players = [Player(id: _currentRoom!.hostId, name: hostName, avatar: hostAvatar, isHost: true)];

    try {
      await _supabase.from('game_rooms').insert({
        'code': roomCode, 'host_id': _currentRoom!.hostId,
        'board_size': boardSize, 'language': _languageToString(language),
        'status': 'waiting', 'created_at': DateTime.now().toIso8601String(),
        'max_players': maxPlayers,
        'total_rounds': safeRounds,
      });
    } catch (e) {
      if (e.toString().contains('23505') || e.toString().contains('duplicate')) {
        roomCode = _generateRoomCode();
        _currentRoom = GameRoom(code: roomCode, hostId: _currentRoom!.hostId, boardSize: boardSize, language: language, status: RoomStatus.waiting, maxPlayers: maxPlayers, totalRounds: safeRounds);
        await _supabase.from('game_rooms').insert({
          'code': roomCode, 'host_id': _currentRoom!.hostId,
          'board_size': boardSize, 'language': _languageToString(language),
          'status': 'waiting', 'created_at': DateTime.now().toIso8601String(),
          'max_players': maxPlayers,
          'total_rounds': safeRounds,
        });
      } else {
        rethrow;
      }
    }

    await _supabase.from('room_players').insert({
      'room_code': roomCode, 'player_id': _currentRoom!.hostId,
      'player_name': hostName, 'player_avatar': hostAvatar, 'is_host': true,
    });

    _roomCode = roomCode;
    await _loadPlayers(roomCode);
    _subscribeToRoomUpdates(roomCode);
    await GameLimitService.incrementCount(hostId, isPremium);
    notifyListeners();
    return roomCode;
  }

  /// Sale de la sala actual
  Future<void> leaveRoom() async {
    if (_currentRoom == null || _currentPlayerId == null) return;
    try {
      // IMPORTANTE: capturamos el estado ANTES de tocar BD, porque las
      // suscripciones streaming pueden refrescar `_players` en mitad de los
      // awaits y dejar la rama de transferencia/borrado en un estado
      // inconsistente (ej. transferir host se salta y luego borrar la sala
      // mientras el otro jugador sigue dentro).
      final roomCode = _currentRoom!.code;
      final leavingPlayerId = _currentPlayerId!;
      final wasHost = isHost;
      final remainingPlayers = _players
          .where((p) => p.id != leavingPlayerId)
          .toList();

      // ── Partida PUNTUABLE en curso: NO se abandona del todo, se deja
      //    REENGANCHABLE ────────────────────────────────────────────────────
      // El reloj corre en el servidor/clientes, así que salir es como levantarse
      // de una partida en vivo: puedes volver mientras dure. Transferimos el host
      // (si lo somos) para que el rival siga jugando y avanzando rondas, guardamos
      // la sala como reenganchable y solo desenganchamos localmente —la sala y
      // nuestra fila siguen VIVAS en el servidor—. Si no volvemos, la partida
      // acaba sola por el reloj y el ELO se aplica igual (perdemos por no sumar).
      if (_isRankedMatch && _isGameActive && !_isGameFinished) {
        debugPrint('🔌 Salida reenganchable de $roomCode');
        if (wasHost && remainingPlayers.isNotEmpty) {
          final newHost = remainingPlayers.first;
          try {
            await _supabase.from('game_rooms')
                .update({'host_id': newHost.id}).eq('code', roomCode);
            await _supabase.from('room_players')
                .update({'is_host': true})
                .eq('room_code', roomCode)
                .eq('player_id', newHost.id);
          } catch (e) {
            debugPrint('❌ transferir host (reenganche): $e');
          }
        }
        await saveRejoinable(roomCode);
        reset();
        return;
      }

      debugPrint('🚪 Saliendo de la sala $roomCode (host=$wasHost, remaining=${remainingPlayers.length})');

      // 1) Si era host y hay sucesor, transferir host ANTES de borrar la
      //    fila propia. De lo contrario el otro cliente se queda sin host.
      if (wasHost && remainingPlayers.isNotEmpty) {
        final newHost = remainingPlayers.first;
        try {
          await _supabase
              .from('game_rooms')
              .update({'host_id': newHost.id})
              .eq('code', roomCode);
          await _supabase
              .from('room_players')
              .update({'is_host': true})
              .eq('room_code', roomCode)
              .eq('player_id', newHost.id);
          debugPrint('👑 Nuevo host asignado: ${newHost.name}');
        } catch (e) {
          debugPrint('❌ Error transfiriendo host: $e');
        }
      }

      // 2) Borrar nuestra propia fila de room_players.
      await _supabase
          .from('room_players')
          .delete()
          .eq('room_code', roomCode)
          .eq('player_id', leavingPlayerId);

      // 3) Si éramos el último jugador, borramos la sala entera.
      if (remainingPlayers.isEmpty) {
        await deleteRoom(roomCode);
      }

      reset();
      debugPrint('✅ Salida de sala exitosa');
    } catch (e) {
      debugPrint('❌ Error al salir de sala: $e');
      rethrow;
    }
  }

  /// Elimina una sala de Supabase
  Future<void> deleteRoom(String roomCode) async {
    try {
      debugPrint('🗑️ Intentando eliminar sala: $roomCode');
      await _supabase.from('game_rounds').delete().eq('room_code', roomCode);
      await _supabase.from('room_players').delete().eq('room_code', roomCode);
      await _supabase.from('game_rooms').delete().eq('code', roomCode);
      debugPrint('✅ Sala $roomCode eliminada correctamente');
      if (_roomCode == roomCode) reset();
    } catch (e) {
      debugPrint('❌ Error al eliminar sala: $e');
      rethrow;
    }
  }

  /// Se une a una sala existente
  Future<void> joinRoom(String roomCode, String playerName, String playerAvatar, String playerId) async {
    // Limpia cualquier resto de partida anterior antes de unirse a la nueva.
    _resetGameSessionState();

    _currentPlayerId = playerId;
    final response = await _supabase.from('game_rooms').select().eq('code', roomCode).single();
    _currentRoom = GameRoom.fromJson(response);
    _boardSize = _currentRoom!.boardSize;
    _roomCode = roomCode;

    if (_currentRoom!.status == RoomStatus.playing) {
      await _loadCurrentRound(roomCode);
    }

    try {
      await _supabase.from('room_players').insert({
        'room_code': roomCode, 'player_id': playerId,
        'player_name': playerName, 'player_avatar': playerAvatar, 'is_host': false,
      });
    } catch (e) {
      // El trigger enforce_room_capacity de migración 017 lanza
      // 'room_full' cuando se llega al máximo. Convertimos a una
      // excepción más legible para que JoinRoomScreen la muestre bien.
      if (e.toString().contains('room_full')) {
        reset();
        throw Exception('Sala llena (${_currentRoom?.maxPlayers ?? 4} jugadores)');
      }
      rethrow;
    }

    _subscribeToRoomUpdates(roomCode);
    notifyListeners();
  }

  /// Engancha el provider a una sala que YA ha creado el emparejador en
  /// servidor (multijugador contra desconocidos).
  ///
  /// A diferencia de [joinRoom], NO inserta en `room_players`: find_match() ya
  /// metió a los dos jugadores al crear la sala. Aquí solo se carga el estado y
  /// se abren las suscripciones Realtime; a partir de ese momento la partida es
  /// idéntica a cualquier otra (el anfitrión llama a [startGame]).
  ///
  /// Marca la sala como PUNTUABLE: al terminar, la partida se registra y mueve
  /// el ELO de la Liga (ver [_reportRankedMatch]).
  Future<void> attachToMatchedRoom(
    String roomCode,
    String playerId, {
    int opponentElo = 1000,
  }) async {
    _resetGameSessionState();

    _currentPlayerId = playerId;
    _isRankedMatch = true;
    _rankedEloResult = null;
    _opponentEloBefore = opponentElo;

    final response =
        await _supabase.from('game_rooms').select().eq('code', roomCode).single();
    _currentRoom = GameRoom.fromJson(response);
    _boardSize = _currentRoom!.boardSize;
    _roomCode = roomCode;

    // Mi ELO y nº de partidas AL EMPEZAR: los guardamos ahora para poder estimar
    // el resultado al instante al terminar, sin una llamada de red. Best-effort:
    // si falla, la estimación cae a 1000/0 y el servidor la corrige igual.
    try {
      final me = await _supabase
          .from('public_players')
          .select('elo, elo_matches')
          .eq('id', playerId)
          .maybeSingle();
      if (me != null) {
        _myEloBefore = (me['elo'] as num?)?.toInt() ?? 1000;
        _myMatchesBefore = (me['elo_matches'] as num?)?.toInt() ?? 0;
      }
    } catch (e) {
      debugPrint('attachToMatchedRoom: no se pudo leer mi ELO: $e');
    }

    await _loadPlayers(roomCode);
    _subscribeToRoomUpdates(roomCode);
    notifyListeners();
  }

  /// Inicia la partida multijugador (alias)
  Future<void> startMultiplayerGame() async => await startGame();

  /// Inicia la partida
  Future<void> startGame() async {
    if (_currentRoom == null) return;
    try {
      _currentRound = 1;
      _playerWords.clear();
      _playerScores.clear();
      _totalPlayerWords.clear();

      DictionaryService.setLanguage(_currentRoom!.language);
      await DictionaryService.initializeLanguage(_currentRoom!.language);

      _currentBoard = GameService.generateBoard(_boardSize, _currentRoom!.language);
      _timeRemaining = GameConfig.boardSizes[_boardSize] ?? 60;
      _playerWords.clear();
      _isRoundBreak = false;
      _isGameFinished = false;

      final startedAt = DateTime.now().toUtc().toIso8601String();

      await _supabase.from('game_rounds').insert({
        'room_code': _currentRoom!.code,
        'round_number': _currentRound,
        'board': _currentBoard,
        'started_at': startedAt,
      });

      await _supabase.from('game_rooms').update({'status': 'playing'}).eq('code', _currentRoom!.code);

      _isGameActive = true;
      _startTimer();
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error al iniciar juego: $e');
      rethrow;
    }
  }

  /// Inicia una nueva ronda
  Future<void> _startRound() async {
    _gameTimer?.cancel();
    _isTimerRunning = false;

    _currentBoard = GameService.generateBoard(_boardSize, _currentRoom?.language);
    _timeRemaining = GameConfig.boardSizes[_boardSize] ?? 60;
    _playerWords.clear();
    _isRoundBreak = false;

    final startedAt = DateTime.now().toUtc().toIso8601String();

    await _supabase.from('game_rounds').insert({
      'room_code': _currentRoom!.code,
      'round_number': _currentRound,
      'board': _currentBoard,
      'started_at': startedAt,
    });

    notifyListeners();
    _startTimer();
  }

  /// Inicia el temporizador
  void _startTimer() {
    if (_isTimerRunning) {
      debugPrint('⚠️ Timer ya está corriendo, ignorando llamada duplicada');
      return;
    }
    _gameTimer?.cancel();
    _isTimerRunning = false;

    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_isGameActive || _isRoundBreak) return;

      _isTimerRunning = true;
      _startOpponentSync();

      _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!_isGameActive || _isRoundBreak) {
          timer.cancel();
          _isTimerRunning = false;
          return;
        }

        if (_timeRemaining > 0) {
          _timeRemaining--;
          // Tic de aviso en los últimos 5 segundos (5, 4, 3, 2, 1).
          if (_timeRemaining >= 1 && _timeRemaining <= 5) {
            AudioService.playCountdown();
          }
          notifyListeners();
        } else {
          timer.cancel();
          _isTimerRunning = false;
          if (_isGameActive) {
            if (isHost) {
              // Solo el host controla el flujo del juego
              _endRound();
            } else {
              // No-host: las puntuaciones ya están actualizadas en vivo
              if (_currentRound < totalRounds) {
                _isRoundBreak = true;
                notifyListeners();
              } else {
                // Última ronda: esperar la señal 'finished' del host
                // y, como fallback, finalizar localmente tras un breve delay
                // para evitar que el cliente se quede atascado en el tablero
                // si el evento de Realtime se demora o se pierde.
                _isGameActive = false;
                notifyListeners();
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (!_isGameFinished) _endGame();
                });
              }
            }
          }
        }
      });
    });
  }

  /// Finaliza la ronda actual
  Future<void> _endRound() async {
    _gameTimer?.cancel();
    _isTimerRunning = false;
    _timeRemaining = 0;

    // Las puntuaciones se actualizan incrementalmente en addPlayerWord, no aquí.
    if (_currentRound < totalRounds) {
      _isRoundBreak = true;
      debugPrint('⏸️ Ronda $_currentRound terminada. Entrando en descanso.');
      notifyListeners();
    } else {
      debugPrint('🏁 Última ronda terminada. Finalizando juego.');
      await _endGame();
    }
  }

  /// Continúa a la siguiente ronda (solo host)
  Future<void> continueToNextRound() async {
    if (!isHost) return;
    if (_currentRound < totalRounds && _isRoundBreak) {
      debugPrint('▶️ Host continuando a ronda ${_currentRound + 1}');
      _isRoundBreak = false;
      _currentRound++;
      _playerWords.clear();

      await _supabase.from('game_rooms').update({'status': 'playing'}).eq('code', _currentRoom!.code);
      await _startRound();
      notifyListeners();
    }
  }

  /// Finaliza la partida (público)
  Future<void> endGame() async => await _endGame();

  /// Finaliza la partida.
  ///
  /// Guarda el historial LOCAL (rápido) y avisa a la UI AL INSTANTE para navegar
  /// a resultados con el marcador en memoria. El trabajo de RED (refinar desde
  /// BD, marcar 'finished', registrar ELO) va en SEGUNDO PLANO: antes se hacía
  /// con `await` ANTES del `notifyListeners`, así que sin conexión la pantalla se
  /// congelaba varios segundos esperando el timeout y parecía un cuelgue.
  Future<void> _endGame() async {
    if (_isGameFinished) return;

    _gameTimer?.cancel();
    _isTimerRunning = false;
    _isGameActive = false;
    _isGameFinished = true;
    _isRoundBreak = false;

    unawaited(clearRejoinable()); // la partida acabó: ya no hay nada que reenganchar

    // ELO al INSTANTE: estimamos el resultado con los datos ya en memoria para
    // que la pantalla de resultados enseñe "ELO X (+/-Y)" sin esperar a la red.
    // El servidor lo confirma después (ver _reportRankedMatch).
    _estimateRankedElo();

    await _saveGameStats(); // local (SharedPreferences), instantáneo
    notifyListeners();      // → game_screen navega a /results ya

    if (_currentRoom != null) {
      unawaited(_finalizeMatchInBackground(_currentRoom!.code));
    }
  }

  /// Cierre de partida en SEGUNDO PLANO (no congela la UI): sube palabras
  /// pendientes, refina el marcador desde BD, marca la sala 'finished' y registra
  /// el ELO. Todo best-effort; si falla por red, el ELO queda encolado para
  /// reintentarse (ver _reportRankedMatch).
  Future<void> _finalizeMatchInBackground(String roomCode) async {
    try {
      await _flushPendingWords();
    } catch (_) {}
    try {
      await _loadAllGameStats(roomCode);
      notifyListeners(); // refina el marcador de resultados si llegó desde BD
    } catch (_) {}
    try {
      await _supabase.from('game_rooms')
          .update({'status': 'finished'}).eq('code', roomCode);
    } catch (e) {
      debugPrint('❌ Error actualizando status: $e');
    }
    await _reportRankedMatch();
    Future.delayed(const Duration(hours: 1), () { _cleanupOldRooms(); });
  }

  /// Registra la partida y aplica el ELO, si la sala venía del emparejamiento.
  ///
  /// El servidor recalcula el marcador sumando `player_words` (idempotente por
  /// sala). Si falla por falta de conexión, la sala se ENCOLA y se reintenta al
  /// reconectar/reabrir la app: así el ELO ya no se pierde en silencio. El flag
  /// `_rankedReportPending` alimenta el aviso "se registrará al reconectar" de la
  /// pantalla de resultados.
  /// Estimación en cliente del ELO tras la partida, para enseñarlo al instante.
  /// Solo aplica a partidas puntuables (emparejamiento) y si pudimos leer mi ELO
  /// al empezar. El valor real del servidor lo reemplaza en [_reportRankedMatch].
  void _estimateRankedElo() {
    if (!_isRankedMatch || _myEloBefore == null || _currentPlayerId == null) {
      return;
    }
    final myScore = _playerScores[_currentPlayerId] ?? 0;
    int opponentScore = 0;
    for (final entry in _playerScores.entries) {
      if (entry.key != _currentPlayerId) {
        opponentScore = entry.value;
        break;
      }
    }
    final delta = EloEstimator.estimateDelta(
      myElo: _myEloBefore!,
      opponentElo: _opponentEloBefore,
      myMatches: _myMatchesBefore,
      myScore: myScore,
      opponentScore: opponentScore,
      rounds: totalRounds,
    );
    _rankedEloResult = MatchEloResult(
      elo: _myEloBefore! + delta,
      eloDelta: delta,
      rated: true,
    );
    _rankedEloIsEstimate = true;
  }

  Future<void> _reportRankedMatch() async {
    if (!_isRankedMatch || _currentRoom == null) return;
    final roomCode = _currentRoom!.code;
    try {
      final result = await MatchmakingService.reportRealtimeMatch(roomCode);
      // El servidor es la autoridad: su valor reemplaza la estimación. Pero si
      // devuelve elo null (sala ya limpiada / sin registrar) y teníamos una
      // estimación válida, la conservamos en vez de dejar la pantalla en blanco.
      if (result.elo != null || _rankedEloResult == null) {
        _rankedEloResult = result;
        _rankedEloIsEstimate = false;
      }
      _rankedReportPending = false;
      await MatchmakingService.clearPendingReport(roomCode);
      debugPrint('🏆 Partida registrada: ELO ${_rankedEloResult?.elo} '
          '(${_rankedEloResult?.eloDelta})');
    } catch (e) {
      debugPrint('❌ Error registrando partida puntuable (se reintentará): $e');
      _rankedReportPending = true;
      await MatchmakingService.savePendingReport(roomCode);
    }
    notifyListeners();
  }

  /// Carga todos los stats del juego desde BD (para resultados precisos entre dispositivos)
  Future<void> _loadAllGameStats(String roomCode) async {
    try {
      final response = await _supabase
          .from('player_words')
          .select('player_id, word')
          .eq('room_code', roomCode);

      for (final row in response as List) {
        final playerId = row['player_id'] as String;
        final word = (row['word'] as String).toUpperCase();
        _totalPlayerWords.putIfAbsent(playerId, () => []);
        if (!_totalPlayerWords[playerId]!.contains(word)) {
          _totalPlayerWords[playerId]!.add(word);
        }
      }

      // Recalcular puntuaciones totales desde BD
      for (final player in _players) {
        final words = _totalPlayerWords[player.id] ?? [];
        _playerScores[player.id] = words.fold(0, (sum, word) => sum + GameService.calculateScore(word));
      }

      debugPrint('📊 Stats cargados desde BD para ${_players.length} jugadores');
    } catch (e) {
      debugPrint('❌ Error cargando stats desde BD: $e');
    }
  }

  /// Carga stats de una ronda específica desde BD
  Future<Map<String, dynamic>> loadRoundStats(String roomCode, int roundNumber) async {
    try {
      final response = await _supabase
          .from('player_words')
          .select('player_id, word')
          .eq('room_code', roomCode)
          .eq('round_number', roundNumber);

      final Map<String, List<String>> wordsByPlayer = {};
      for (final row in response as List) {
        final playerId = row['player_id'] as String;
        final word = row['word'] as String;
        wordsByPlayer.putIfAbsent(playerId, () => []);
        wordsByPlayer[playerId]!.add(word);
      }

      final Map<String, int> scoresByPlayer = {};
      wordsByPlayer.forEach((playerId, words) {
        scoresByPlayer[playerId] = words.fold(0, (sum, word) => sum + GameService.calculateScore(word));
      });

      return {'words': wordsByPlayer, 'scores': scoresByPlayer};
    } catch (e) {
      debugPrint('❌ Error cargando stats ronda: $e');
      return {'words': <String, List<String>>{}, 'scores': <String, int>{}};
    }
  }

  /// Calcula la puntuación ACUMULADA por jugador sumando todas las rondas
  /// jugadas hasta [upToRound] (incluida). Devuelve un mapa player_id -> total.
  /// Se usa en la pantalla entre rondas para mostrar el marcador global.
  Future<Map<String, int>> loadCumulativeScores(
      String roomCode, int upToRound) async {
    try {
      final response = await _supabase
          .from('player_words')
          .select('player_id, word, round_number')
          .eq('room_code', roomCode)
          .lte('round_number', upToRound);

      final Map<String, int> totalByPlayer = {};
      for (final row in response as List) {
        final playerId = row['player_id'] as String;
        final word = row['word'] as String;
        totalByPlayer[playerId] =
            (totalByPlayer[playerId] ?? 0) + GameService.calculateScore(word);
      }
      return totalByPlayer;
    } catch (e) {
      debugPrint('❌ Error cargando stats acumuladas: $e');
      return <String, int>{};
    }
  }

  /// Resincroniza el timer con el servidor (útil tras desbloqueo de pantalla)
  Future<void> resyncTimer(String roomCode) async {
    if (!_isGameActive || _isRoundBreak) return;
    try {
      final response = await _supabase
          .from('game_rounds')
          .select('started_at')
          .eq('room_code', roomCode)
          .order('round_number', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response != null) {
        final startedAt = DateTime.parse(response['started_at'] as String).toUtc();
        final elapsed = DateTime.now().toUtc().difference(startedAt).inSeconds;
        final totalTime = GameConfig.boardSizes[_boardSize] ?? 60;
        final remaining = (totalTime - elapsed).clamp(0, totalTime);
        _timeRemaining = remaining;
        notifyListeners();
        if (remaining <= 0 && isHost && !_isRoundBreak && !_isGameFinished) {
          _endRound();
        }
      }
    } catch (e) {
      debugPrint('❌ Error resync timer: $e');
    }
  }

  /// Guarda el historial de palabras del jugador local en SharedPreferences.
  /// Las estadísticas multijugador (multiplayer_games, multiplayer_wins, etc.)
  /// las incrementa ResultsScreen vía StatsService.updateMultiplayerStats —
  /// aquí NO debemos llamar a StatsService.saveGame porque internamente
  /// llama a updatePracticeStats y eso doblaría/contaminaría las stats.
  Future<void> _saveGameStats() async {
    try {
      final localPlayerId = _currentPlayerId;
      if (localPlayerId == null) return;

      final playerWords = _totalPlayerWords[localPlayerId] ?? [];
      for (final word in playerWords) {
        await StatsService.saveWordToHistory(word);
      }

      debugPrint('💾 Historial de palabras guardado: ${playerWords.length} palabras');
    } catch (e) {
      debugPrint('❌ Error guardando historial de palabras: $e');
    }
  }

  /// Agrega una palabra encontrada (persiste en BD)
  Future<void> addPlayerWord(String playerId, String word) async {
    if (_currentRoom == null) return;

    _playerWords.putIfAbsent(playerId, () => []);
    _totalPlayerWords.putIfAbsent(playerId, () => []);

    if (_playerWords[playerId]!.contains(word.toUpperCase())) return;

    _playerWords[playerId]!.add(word.toUpperCase());
    if (!_totalPlayerWords[playerId]!.contains(word.toUpperCase())) {
      _totalPlayerWords[playerId]!.add(word.toUpperCase());
    }

    // Actualiza la puntuación en vivo (incremental).
    // Las sumatorias por ronda en _endRound y en el timer non-host se eliminaron
    // para no contar dos veces; _loadAllGameStats recalcula desde BD al finalizar.
    _playerScores[playerId] =
        (_playerScores[playerId] ?? 0) + GameService.calculateScore(word);

    notifyListeners();

    // Persistir en BD para compartir con otros dispositivos.
    final row = {
      'room_code': _currentRoom!.code,
      'round_number': _currentRound,
      'player_id': playerId,
      'word': word.toLowerCase(),
      'found_at': DateTime.now().toUtc().toIso8601String(),
    };
    try {
      await _supabase.from('player_words').upsert(row);
    } catch (e) {
      // Corte de conexión: la encolamos para reintentarla. Si se perdiera, esta
      // palabra no contaría en la puntuación (el servidor suma player_words).
      debugPrint('⚠️ Error guardando palabra en BD, se reintentará: $e');
      _pendingWords.add(row);
    }
  }

  /// Reintenta subir las palabras que quedaron pendientes por un corte de red.
  /// Best-effort: las que vuelvan a fallar se reencolan.
  Future<void> _flushPendingWords() async {
    if (_pendingWords.isEmpty) return;
    final batch = List<Map<String, dynamic>>.from(_pendingWords);
    _pendingWords.clear();
    for (final row in batch) {
      try {
        await _supabase.from('player_words').upsert(row);
      } catch (e) {
        _pendingWords.add(row);
      }
    }
  }

  /// Sondea la BD cada 2 s durante la ronda para que el marcador del RIVAL
  /// (palabras y puntos) se vea en vivo. `player_words` no está en la
  /// publicación de Realtime, así que no llega por stream: se sondea.
  /// Solo se reconstruyen los datos de los rivales; los del jugador local los
  /// gestiona `addPlayerWord` de forma incremental.
  void _startOpponentSync() {
    _opponentSyncTimer?.cancel();
    _opponentSyncTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      final code = _currentRoom?.code;
      if (code == null || !_isGameActive || _isRoundBreak || _isGameFinished) {
        return;
      }
      _flushPendingWords(); // reintenta palabras que se quedaron sin subir
      _syncOpponentWords(code);
    });
  }

  void _stopOpponentSync() {
    _opponentSyncTimer?.cancel();
    _opponentSyncTimer = null;
  }

  /// Reconstruye (idempotente) el marcador en vivo de los rivales desde BD:
  /// puntuación acumulada de toda la partida y palabras de la ronda actual.
  Future<void> _syncOpponentWords(String roomCode) async {
    try {
      final response = await _supabase
          .from('player_words')
          .select('player_id, word, round_number')
          .eq('room_code', roomCode);

      final localId = _currentPlayerId;
      final Map<String, List<String>> roundWords = {};
      final Map<String, List<String>> allWords = {};
      final Map<String, int> totals = {};
      for (final row in response as List) {
        final pid = row['player_id'] as String;
        if (pid == localId) continue; // el local lo lleva addPlayerWord
        final word = (row['word'] as String).toUpperCase();
        final rn = (row['round_number'] as num).toInt();
        allWords.putIfAbsent(pid, () => []);
        if (!allWords[pid]!.contains(word)) {
          allWords[pid]!.add(word);
          totals[pid] = (totals[pid] ?? 0) + GameService.calculateScore(word);
        }
        if (rn == _currentRound) {
          roundWords.putIfAbsent(pid, () => []);
          if (!roundWords[pid]!.contains(word)) roundWords[pid]!.add(word);
        }
      }

      var changed = false;
      totals.forEach((pid, score) {
        if (_playerScores[pid] != score) {
          _playerScores[pid] = score;
          changed = true;
        }
      });
      allWords.forEach((pid, words) => _totalPlayerWords[pid] = words);
      roundWords.forEach((pid, words) {
        if ((_playerWords[pid]?.length ?? 0) != words.length) {
          _playerWords[pid] = words;
          changed = true;
        }
      });
      if (changed) notifyListeners();
    } catch (e) {
      debugPrint('❌ Error sincronizando marcador del rival: $e');
    }
  }

  /// Carga las palabras de jugadores (legacy - en memoria)
  Future<void> loadPlayerWords(String roomCode, int roundNumber) async {
    for (final player in _players) {
      _playerWords.putIfAbsent(player.id, () => []);
    }
    notifyListeners();
  }

  /// Carga jugadores
  Future<void> _loadPlayers(String roomCode) async {
    try {
      final response = await _supabase.from('room_players').select().eq('room_code', roomCode);
      _players = (response as List).map((p) => Player.fromJson(p as Map<String, dynamic>)).toList();
      if (kDebugMode) debugPrint('👥 Jugadores cargados: ${_players.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error loading players: $e');
    }
  }

  // ── Reenganche a una partida en curso (tras salir o cerrar la app) ─────────
  static const _kRejoinRoom = 'rejoinable_room';

  /// Guarda la sala como reenganchable al salir de una partida puntuable viva.
  static Future<void> saveRejoinable(String roomCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kRejoinRoom, roomCode);
  }

  static Future<void> clearRejoinable() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kRejoinRoom);
  }

  /// Código de la sala reenganchable si SIGUE 'playing'; null si ya terminó (y en
  /// ese caso limpia el registro). Sin red, devuelve el código guardado y deja
  /// que el usuario decida.
  static Future<String?> getRejoinableRoom() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kRejoinRoom);
    if (code == null) return null;
    try {
      final row = await Supabase.instance.client
          .from('game_rooms')
          .select('status')
          .eq('code', code)
          .maybeSingle();
      if ((row?['status'] as String?) == 'playing') return code;
    } catch (_) {
      return code;
    }
    await prefs.remove(_kRejoinRoom);
    return null;
  }

  /// Se ha restaurado la conexión tras un corte: reabrimos los streams (pueden
  /// haber quedado muertos), recuperamos el estado de la sala y del marcador y
  /// subimos las palabras que quedaron pendientes. Es el "reenganche" de un corte
  /// momentáneo mientras seguimos en la pantalla de la partida.
  void _onReconnected() {
    final code = _currentRoom?.code;
    if (code == null || _isGameFinished) return;
    debugPrint('🔄 Conexión restaurada: reenganchando a $code');
    _subscribeToRoomUpdates(code);
    _loadRoomStatus(code);
    _syncOpponentWords(code);
    _flushPendingWords();
  }

  /// Suscribe a actualizaciones
  void _subscribeToRoomUpdates(String roomCode) {
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    _roundsChannel?.unsubscribe();

    // Un único callback de reconexión vivo por sesión: quitar antes de añadir
    // evita duplicados si esto se llama de nuevo (p. ej. al reenganchar).
    ReconnectionService.removeReconnectionCallback(_onReconnected);
    ReconnectionService.addReconnectionCallback(_onReconnected);

    _loadPlayers(roomCode);

    _playersSubscription = _supabase
        .from('room_players')
        .stream(primaryKey: ['room_code', 'player_id'])
        .eq('room_code', roomCode)
        .listen((data) {
      try {
        final newPlayers = data.map((p) => Player.fromJson(p)).toList();
        if (!_playersEqual(_players, newPlayers)) {
          _players = newPlayers;
          debugPrint('👥 Jugadores actualizados: ${_players.length}');
          notifyListeners();
        }
      } catch (e) {
        debugPrint('❌ Error procesando stream de jugadores: $e');
      }
    }, onError: (error) {
      debugPrint('❌ Error en stream de jugadores: $error');
    }, cancelOnError: false);

    _playersRefreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentRoom?.code != roomCode) { timer.cancel(); return; }
      _loadPlayers(roomCode);
    });

    _roomSubscription = _supabase
        .from('game_rooms')
        .stream(primaryKey: ['code'])
        .eq('code', roomCode)
        .listen((data) {
      try {
        if (data.isNotEmpty) {
          final roomData = data.first;
          final status = roomData['status'] as String?;
          _currentRoom = GameRoom.fromJson(roomData);

          if (status == 'playing') {
            debugPrint('▶️ Estado de sala = playing');
            if (!_isGameActive || _currentBoard == null || _currentBoard!.isEmpty) {
              debugPrint('📥 Cargando ronda para cliente...');
              _isGameActive = true;
              _isRoundBreak = false;
              _loadCurrentRound(roomCode);
            }
            // Las transiciones de ronda las gestiona _roundsChannel (INSERT en
            // game_rounds) + pollRoundBreakStatus. NO disparamos _loadCurrentRound
            // aquí cuando estamos en break porque este stream también se activa
            // ante cambios cosméticos del row (p.ej. host_id al transferir host)
            // y eso causaría una recarga errónea de la ronda en curso.
          } else if (status == 'finished') {
            debugPrint('🏁 Estado de sala cambiado a finished');
            if (!_isGameFinished) {
              _endGame();
            }
          }

          notifyListeners();
        }
      } catch (e) {
        debugPrint('❌ Error procesando stream de sala: $e');
      }
    }, onError: (error) {
      debugPrint('❌ Error en stream de sala: $error');
      _loadRoomStatus(roomCode);
    }, cancelOnError: false);

    // Suscribirse a nuevas rondas (para no-host en descanso entre rondas)
    _roundsChannel = _supabase
        .channel('game_rounds:$roomCode')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'game_rounds',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'room_code',
            value: roomCode,
          ),
          callback: (payload) {
            debugPrint('🎯 Nueva ronda insertada en BD');
            if (_isRoundBreak) {
              debugPrint('▶️ Cargando nueva ronda desde canal de rondas');
              _isRoundBreak = false;
              _playerWords.clear();
              _currentBoard = null;
              _loadCurrentRound(roomCode);
              notifyListeners();
            }
          },
        )
        .subscribe();
  }

  /// Carga estado de la sala
  Future<void> _loadRoomStatus(String roomCode) async {
    try {
      final response = await _supabase.from('game_rooms').select()
          .eq('code', roomCode).maybeSingle();
      if (response != null) {
        _currentRoom = GameRoom.fromJson(response);
        if (_currentRoom!.status == RoomStatus.playing && !_isGameActive) {
          _isGameActive = true;
          await _loadCurrentRound(roomCode);
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ Error cargando estado de sala: $e');
    }
  }

  /// Carga ronda actual (público)
  Future<void> loadCurrentRoundForClient(String roomCode) async {
    await _loadCurrentRound(roomCode);
  }

  /// Polling fallback para no-host en RoundBreakScreen: verifica si hay nueva ronda o juego terminado
  Future<void> pollRoundBreakStatus(String roomCode) async {
    if (!_isRoundBreak && !_isGameActive) return;
    try {
      final roomData = await _supabase
          .from('game_rooms')
          .select('status')
          .eq('code', roomCode)
          .maybeSingle();

      if (roomData == null) return;
      final status = roomData['status'] as String?;

      if (status == 'finished' && !_isGameFinished) {
        debugPrint('🔄 Polling detectó juego terminado');
        await _endGame();
        return;
      }

      if (status == 'playing' && _isRoundBreak) {
        // Hay una ronda nueva — cargar el tablero más reciente
        final roundData = await _supabase
            .from('game_rounds')
            .select('round_number')
            .eq('room_code', roomCode)
            .order('round_number', ascending: false)
            .limit(1)
            .maybeSingle();

        if (roundData != null) {
          final newRoundNumber = roundData['round_number'] as int? ?? _currentRound;
          if (newRoundNumber > _currentRound) {
            debugPrint('🔄 Polling detectó nueva ronda $newRoundNumber');
            _isRoundBreak = false;
            _playerWords.clear();
            _currentBoard = null;
            await _loadCurrentRound(roomCode);
            notifyListeners();
          }
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error en polling de estado de ronda: $e');
    }
  }

  /// Carga ronda actual
  Future<void> _loadCurrentRound(String roomCode) async {
    try {
      debugPrint('📥 Cargando ronda para sala $roomCode');

      Map<String, dynamic>? roundData;
      int retries = 5;

      while (retries > 0 && roundData == null) {
        try {
          final response = await _supabase
              .from('game_rounds')
              .select()
              .eq('room_code', roomCode)
              .order('round_number', ascending: false)
              .limit(1)
              .maybeSingle();

          if (response != null) {
            roundData = response;
            break;
          }
        } catch (e) {
          debugPrint('⚠️ Intento de carga falló, reintentando... ($retries restantes)');
          retries--;
          if (retries > 0) await Future.delayed(const Duration(milliseconds: 200));
        }
      }

      if (roundData != null) {
        _currentRound = roundData['round_number'] as int? ?? 1;

        if (_currentRoom != null) {
          DictionaryService.setLanguage(_currentRoom!.language);
          await DictionaryService.initializeLanguage(_currentRoom!.language);
        }

        final boardData = roundData['board'];
        if (boardData != null) {
          _currentBoard = List<List<String>>.from(
            (boardData as List).map((row) => List<String>.from(row as List)));
          debugPrint('📋 Tablero cargado: ${_currentBoard!.length}x${_currentBoard!.length}');
        }

        _isGameActive = true;

        final startedAt = DateTime.parse(roundData['started_at'] as String).toUtc();
        final now = DateTime.now().toUtc();
        final elapsed = now.difference(startedAt).inSeconds;
        final totalTime = GameConfig.boardSizes[_boardSize] ?? 60;
        _timeRemaining = (totalTime - elapsed).clamp(0, totalTime);

        debugPrint('⏱️ Tiempo restante: $_timeRemaining segundos');

        if (_timeRemaining == 0) {
          debugPrint('⏰ Tiempo terminado, finalizando ronda');
          _isGameActive = true;
          if (isHost) await _endRound();
          return;
        }

        await loadPlayerWords(roomCode, _currentRound);
        notifyListeners();

        if (_timeRemaining > 0 && _isGameActive && !_isRoundBreak) {
          _startTimer();
        }
      } else {
        debugPrint('❌ No se encontró ronda después de $retries intentos');
      }
    } catch (e) {
      debugPrint('❌ Error loading round: $e');
      Future.delayed(const Duration(seconds: 1), () {
        if (_isGameActive && (_currentBoard == null || _currentBoard!.isEmpty)) {
          _loadCurrentRound(roomCode);
        }
      });
    }
  }

  String _generateRoomCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(6, (i) => chars[random.nextInt(chars.length)]).join();
  }

  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es: return 'es';
      case GameLanguage.enUS: return 'en_US';
      case GameLanguage.enGB: return 'en_GB';
      case GameLanguage.fr: return 'fr';
      case GameLanguage.de: return 'de';
      case GameLanguage.it: return 'it';
      case GameLanguage.ptBR: return 'pt_BR';
      case GameLanguage.ptPT: return 'pt_PT';
      case GameLanguage.nl: return 'nl';
      case GameLanguage.id: return 'id';
      case GameLanguage.tr: return 'tr';
      case GameLanguage.pl: return 'pl';
    }
  }

  bool _playersEqual(List<Player> list1, List<Player> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      final p1 = list1[i];
      final p2Found = list2.any((p) => p.id == p1.id && p.isHost == p1.isHost && p.name == p1.name);
      if (!p2Found) return false;
    }
    return true;
  }

  /// Resetea el provider a su estado inicial
  void reset() {
    ReconnectionService.removeReconnectionCallback(_onReconnected);
    _pendingWords.clear();
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    _gameTimer?.cancel();
    _stopOpponentSync();
    _roundsChannel?.unsubscribe();
    _currentRoom = null;
    _players.clear();
    _currentRound = 0;
    _currentBoard = null;
    _timeRemaining = 60;
    _isGameActive = false;
    _isTimerRunning = false;
    _isRoundBreak = false;
    _isGameFinished = false;
    _playerWords.clear();
    _playerScores.clear();
    _totalPlayerWords.clear();
    _currentPlayerId = null;
    _roomCode = null;
    _currentWord = null;
    _foundWords.clear();
    _currentPath.clear();
    _visitedCells.clear();
    _roundsChannel = null;
    notifyListeners();
  }

  @override
  void dispose() {
    ReconnectionService.removeReconnectionCallback(_onReconnected);
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    _gameTimer?.cancel();
    _stopOpponentSync();
    _roundsChannel?.unsubscribe();
    super.dispose();
  }
}
