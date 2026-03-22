// providers/game_provider.dart - VERSIÓN COMPLETA CON TODAS LAS CORRECCIONES
import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/game_room.dart';
import '../models/player.dart';
import '../services/game_service.dart';
import '../services/stats_service.dart';
import '../services/dictionary_service.dart';
import '../utils/constants.dart';
import '../services/game_limit_service.dart';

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
  final List<String> _foundWords = [];
  final List<Map<String, int>> _currentPath = [];
  final Set<String> _visitedCells = {};
  StreamSubscription? _playersSubscription;
  StreamSubscription? _roomSubscription;
  Timer? _playersRefreshTimer;
  Timer? _gameTimer;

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
  
  /// Verifica si el usuario es el host
  bool get isHost {
    if (_currentRoom == null || _currentPlayerId == null) return false;
    return _currentRoom!.hostId == _currentPlayerId;
  }

  final _supabase = Supabase.instance.client;

  /// Limpia partidas antiguas o terminadas (más de 1 hora)
  Future<void> _cleanupOldRooms() async {
    try {
      final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1)).toIso8601String();
      
      // Eliminar partidas terminadas
      await _supabase
          .from('game_rooms')
          .delete()
          .eq('status', 'finished');
      
      // Eliminar partidas antiguas (más de 1 hora)
      await _supabase
          .from('game_rooms')
          .delete()
          .lt('created_at', oneHourAgo);
      
      debugPrint('✅ Limpieza de partidas antiguas completada');
    } catch (e) {
      debugPrint('❌ Error al limpiar partidas antiguas: $e');
    }
  }

  /// Crea una nueva sala de juego
  Future<String> createRoom(
    String hostName,
    String hostAvatar,
    int boardSize,
    String hostId, {
    GameLanguage language = GameLanguage.enGB,
    bool isPremium = false,
  }) async {
    // Verificar límite diario para usuarios FREE
    if (!isPremium) {
      final canCreate = await GameLimitService.canCreateGame(hostId, isPremium);
      if (!canCreate) {
        throw const GameLimitExceededException();
      }
    }

    // Limpiar partidas antiguas antes de crear una nueva (en background, no bloquea)
    unawaited(_cleanupOldRooms());
    
    _boardSize = boardSize;
    _currentPlayerId = hostId;
    
    String roomCode = _generateRoomCode();
    int attempts = 0;
    const maxAttempts = 10;
    
    // Intentar crear una sala con un código único
    while (attempts < maxAttempts) {
      try {
        // Verificar si el código ya existe
        final existing = await _supabase
            .from('game_rooms')
            .select('code')
            .eq('code', roomCode)
            .maybeSingle();
        
        if (existing == null) {
          // El código no existe, podemos usarlo
          break;
        }
        
        // El código existe, generar uno nuevo
        roomCode = _generateRoomCode();
        attempts++;
        if (attempts >= maxAttempts) {
          throw Exception('No se pudo generar un código único después de $maxAttempts intentos');
        }
      } catch (e) {
        // Si hay un error diferente a duplicado, relanzarlo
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
    
    _currentRoom = GameRoom(
      code: roomCode,
      hostId: hostId,
      boardSize: boardSize,
      language: language,
      status: RoomStatus.waiting,
    );

    _players = [
      Player(
        id: _currentRoom!.hostId,
        name: hostName,
        avatar: hostAvatar,
        isHost: true,
      ),
    ];

    // Crear sala en Supabase
    try {
      await _supabase.from('game_rooms').insert({
        'code': roomCode,
        'host_id': _currentRoom!.hostId,
        'board_size': boardSize,
        'language': _languageToString(language),
        'status': 'waiting',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Si aún hay un error de duplicado, regenerar y reintentar
      if (e.toString().contains('23505') || e.toString().contains('duplicate')) {
        // Regenerar código y reintentar una vez más
        roomCode = _generateRoomCode();
        _currentRoom = GameRoom(
          code: roomCode,
          hostId: _currentRoom!.hostId,
          boardSize: boardSize,
          language: language,
          status: RoomStatus.waiting,
        );
        await _supabase.from('game_rooms').insert({
          'code': roomCode,
          'host_id': _currentRoom!.hostId,
          'board_size': boardSize,
          'language': _languageToString(language),
          'status': 'waiting',
          'created_at': DateTime.now().toIso8601String(),
        });
      } else {
        rethrow;
      }
    }

    // Insertar el host en room_players
    await _supabase.from('room_players').insert({
      'room_code': roomCode,
      'player_id': _currentRoom!.hostId,
      'player_name': hostName,
      'player_avatar': hostAvatar,
      'is_host': true,
    });

    // Guardar el código de sala
    _roomCode = roomCode;

    // Cargar jugadores iniciales después de insertar el host
    await _loadPlayers(roomCode);

    // Suscribirse a cambios en tiempo real
    _subscribeToRoomUpdates(roomCode);

    // Registrar la partida en el contador diario (fire-and-forget el remoto)
    await GameLimitService.incrementCount(hostId, isPremium);

    notifyListeners();
    return roomCode;
  }

  /// Sale de la sala actual
  Future<void> leaveRoom() async {
    if (_currentRoom == null || _currentPlayerId == null) return;
    
    try {
      debugPrint('🚪 Saliendo de la sala ${_currentRoom!.code}');
      
      // Eliminar jugador de room_players
      await _supabase
          .from('room_players')
          .delete()
          .eq('room_code', _currentRoom!.code)
          .eq('player_id', _currentPlayerId!);
      
      // Si era el host y hay otros jugadores, asignar nuevo host
      if (isHost && _players.length > 1) {
        final newHost = _players.firstWhere(
          (p) => p.id != _currentPlayerId,
          orElse: () => _players.first,
        );
        
        await _supabase
            .from('game_rooms')
            .update({'host_id': newHost.id})
            .eq('code', _currentRoom!.code);
        
        await _supabase
            .from('room_players')
            .update({'is_host': true})
            .eq('room_code', _currentRoom!.code)
            .eq('player_id', newHost.id);
        
        debugPrint('👑 Nuevo host asignado: ${newHost.name}');
      }
      
      // Si era el último jugador, eliminar la sala
      if (_players.length == 1) {
        await deleteRoom(_currentRoom!.code);
      }
      
      // Limpiar estado local
      reset();
      
      debugPrint('✅ Salida de sala exitosa');
    } catch (e) {
      debugPrint('❌ Error al salir de sala: $e');
      rethrow;
    }
  }

  /// Elimina una sala de Supabase (solo puede hacerlo el host o si está vacía)
  Future<void> deleteRoom(String roomCode) async {
    try {
      debugPrint('🗑️ Intentando eliminar sala: $roomCode');
      
      // Eliminar todas las palabras de jugadores
      await _supabase
          .from('player_words')
          .delete()
          .eq('room_code', roomCode);
      
      // Eliminar todas las rondas
      await _supabase
          .from('game_rounds')
          .delete()
          .eq('room_code', roomCode);
      
      // Eliminar todos los jugadores
      await _supabase
          .from('room_players')
          .delete()
          .eq('room_code', roomCode);
      
      // Eliminar la sala
      await _supabase
          .from('game_rooms')
          .delete()
          .eq('code', roomCode);
      
      debugPrint('✅ Sala $roomCode eliminada correctamente');
      
      // Limpiar estado local si es la sala actual
      if (_roomCode == roomCode) {
        reset();
      }
    } catch (e) {
      debugPrint('❌ Error al eliminar sala: $e');
      rethrow;
    }
  }

  /// Se une a una sala existente
  Future<void> joinRoom(String roomCode, String playerName, String playerAvatar, String playerId) async {
    _currentPlayerId = playerId;
    
    // Verificar que la sala existe
    final response = await _supabase
        .from('game_rooms')
        .select()
        .eq('code', roomCode)
        .single();

    _currentRoom = GameRoom.fromJson(response);
    _boardSize = _currentRoom!.boardSize;
    _roomCode = roomCode;

    // Si el juego ya está en curso, cargar el estado actual
    if (_currentRoom!.status == RoomStatus.playing) {
      await _loadCurrentRound(roomCode);
    }

    // Agregar jugador a la sala
    await _supabase.from('room_players').insert({
      'room_code': roomCode,
      'player_id': playerId,
      'player_name': playerName,
      'player_avatar': playerAvatar,
      'is_host': false,
    });

    _subscribeToRoomUpdates(roomCode);
    notifyListeners();
  }

  /// Inicia la partida multijugador (alias para mantener compatibilidad)
  Future<void> startMultiplayerGame() async {
    return await startGame();
  }

  /// Inicia la partida
  Future<void> startGame() async {
    if (_currentRoom == null) return;

    try {
      _currentRound = 1;
      _playerWords.clear();
      _playerScores.clear();
      
      // Configurar el idioma del diccionario
      DictionaryService.setLanguage(_currentRoom!.language);
      await DictionaryService.initializeLanguage(_currentRoom!.language);

      // Generar tablero y preparar datos ANTES de insertar en BD
      _currentBoard = GameService.generateBoard(_boardSize);
      _timeRemaining = GameConfig.boardSizes[_boardSize] ?? 60;
      _playerWords.clear();
      _isRoundBreak = false;
      
      // Usar un timestamp preciso para sincronización
      final startedAt = DateTime.now().toIso8601String();
      
      // Insertar ronda en Supabase PRIMERO
      await _supabase.from('game_rounds').insert({
        'room_code': _currentRoom!.code,
        'round_number': _currentRound,
        'board': _currentBoard,
        'started_at': startedAt,
      });

      // Luego actualizar estado en Supabase
      await _supabase
          .from('game_rooms')
          .update({'status': 'playing'})
          .eq('code', _currentRoom!.code);

      // Marcar el juego como activo DESPUÉS de que todo esté en BD
      _isGameActive = true;
      
      // Iniciar timer del host
      _startTimer();
      
      // Notificar después de que todo esté listo
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error al iniciar juego: $e');
      rethrow;
    }
  }

  /// Inicia una nueva ronda
  Future<void> _startRound() async {
    // Cancelar timer anterior si existe
    _gameTimer?.cancel();
    _isTimerRunning = false;
    
    // Generar tablero y preparar datos
    _currentBoard = GameService.generateBoard(_boardSize);
    _timeRemaining = GameConfig.boardSizes[_boardSize] ?? 60;
    _playerWords.clear();
    _isRoundBreak = false;

    // Usar un timestamp preciso para sincronización
    final startedAt = DateTime.now().toIso8601String();

    // Insertar la nueva ronda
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
    // Prevenir múltiples timers
    if (_isTimerRunning) {
      debugPrint('⚠️ Timer ya está corriendo, ignorando llamada duplicada');
      return;
    }
    
    // Cancelar timer anterior si existe
    _gameTimer?.cancel();
    _isTimerRunning = false;
    
    // Pequeño delay para asegurar que el estado esté sincronizado
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!_isGameActive || _isRoundBreak) return;
      
      _isTimerRunning = true;
      
      _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!_isGameActive || _isRoundBreak) {
          timer.cancel();
          _isTimerRunning = false;
          return;
        }
        
        if (_timeRemaining > 0) {
          _timeRemaining--;
          notifyListeners();
        } else {
          timer.cancel();
          _isTimerRunning = false;
          if (_isGameActive) {
            _endRound();
          }
        }
      });
    });
  }

  /// Finaliza la ronda actual
  Future<void> _endRound() async {
    // Asegurar que el timer esté detenido
    _gameTimer?.cancel();
    _isTimerRunning = false;
    _timeRemaining = 0;
    
    // Calcular puntuaciones de la ronda
    _playerWords.forEach((playerId, words) {
      int roundScore = 0;
      for (final word in words) {
        roundScore += GameService.calculateScore(word);
      }
      _playerScores[playerId] = (_playerScores[playerId] ?? 0) + roundScore;
    });

    if (_currentRound < GameConfig.maxRounds) {
      _isRoundBreak = true;
      debugPrint('⏸️ Ronda $_currentRound terminada. Entrando en descanso.');
      notifyListeners();
    } else {
      debugPrint('🏁 Última ronda terminada. Finalizando juego.');
      await _endGame();
    }
  }

  /// Continúa a la siguiente ronda
  Future<void> continueToNextRound() async {
    if (_currentRound < GameConfig.maxRounds && _isRoundBreak) {
      debugPrint('▶️ Host continuando a ronda ${_currentRound + 1}');
      _isRoundBreak = false;
      _currentRound++;
      
      _playerWords.clear();
      
      await _supabase
          .from('game_rooms')
          .update({'status': 'playing'})
          .eq('code', _currentRoom!.code);
      
      await _startRound();
      notifyListeners();
    }
  }

  /// Finaliza la partida
  Future<void> _endGame() async {
    if (_isGameFinished) return;
    
    _gameTimer?.cancel();
    _isTimerRunning = false;
    _isGameActive = false;
    _isGameFinished = true;
    _isRoundBreak = false;
    
    if (_currentRoom != null) {
      _playerWords.clear();
      
      for (int round = 1; round <= _currentRound; round++) {
        await loadPlayerWords(_currentRoom!.code, round);
      }
      
      debugPrint('📊 Palabras finales: ${_playerWords.map((k, v) => MapEntry(k, v.length))}');
      await _saveGameStats();
    }
    
    await _supabase
        .from('game_rooms')
        .update({'status': 'finished'})
        .eq('code', _currentRoom!.code);
    
    Future.delayed(const Duration(hours: 1), () {
      _cleanupOldRooms();
    });
    
    notifyListeners();
  }
  
  /// Guarda las estadísticas de la partida
  Future<void> _saveGameStats() async {
    try {
      final sortedPlayers = List.from(_players)
        ..sort((a, b) {
          final scoreA = _playerScores[a.id] ?? 0;
          final scoreB = _playerScores[b.id] ?? 0;
          return scoreB.compareTo(scoreA);
        });
      
      final winner = sortedPlayers.isNotEmpty ? sortedPlayers.first : null;
      
      for (final player in _players) {
        final playerWords = _playerWords[player.id] ?? [];
        final playerScore = _playerScores[player.id] ?? 0;
        final won = winner != null && winner.id == player.id;
        
        await StatsService.saveGame(
          won: won,
          words: playerWords,
          totalScore: playerScore,
          boardSize: _boardSize,
        );
      }
      
      debugPrint('💾 Estadísticas guardadas para ${_players.length} jugadores');
    } catch (e) {
      debugPrint('❌ Error guardando estadísticas: $e');
    }
  }
  
  /// Finaliza la partida (público)
  Future<void> endGame() async {
    await _endGame();
  }

  /// Agrega una palabra encontrada
  Future<void> addPlayerWord(String playerId, String word) async {
    if (_currentRoom == null) return;
    
    if (!_playerWords.containsKey(playerId)) {
      _playerWords[playerId] = [];
    }
    if (_playerWords[playerId]!.contains(word.toUpperCase())) {
      return;
    }
    
    _playerWords[playerId]!.add(word.toUpperCase());
    notifyListeners();
    
    try {
      await _supabase.from('player_words').insert({
        'room_code': _currentRoom!.code,
        'round_number': _currentRound,
        'player_id': playerId,
        'word': word.toUpperCase(),
        'found_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (e.toString().contains('duplicate') || e.toString().contains('23505')) {
        debugPrint('⚠️ Palabra ya existe en BD: $word');
      } else {
        debugPrint('❌ No se pudo guardar palabra en BD: $e');
      }
    }
  }
  
  /// Carga las palabras de jugadores
  Future<void> loadPlayerWords(String roomCode, int roundNumber) async {
    try {
      final response = await _supabase
          .from('player_words')
          .select('player_id, word')
          .eq('room_code', roomCode)
          .eq('round_number', roundNumber);
      
      final Map<String, List<String>> newPlayerWords = {};
      for (final row in response) {
        final playerId = row['player_id'] as String;
        final word = (row['word'] as String).toUpperCase();
        
        if (!newPlayerWords.containsKey(playerId)) {
          newPlayerWords[playerId] = [];
        }
        if (!newPlayerWords[playerId]!.contains(word)) {
          newPlayerWords[playerId]!.add(word);
        }
      }
      
      bool hasChanges = false;
      if (_playerWords.length != newPlayerWords.length) {
        hasChanges = true;
      } else {
        for (final playerId in newPlayerWords.keys) {
          final oldWords = _playerWords[playerId] ?? [];
          final newWords = newPlayerWords[playerId] ?? [];
          if (oldWords.length != newWords.length || 
              !oldWords.every((w) => newWords.contains(w))) {
            hasChanges = true;
            break;
          }
        }
      }
      
      if (newPlayerWords.isNotEmpty || hasChanges) {
        for (final playerId in newPlayerWords.keys) {
          if (!_playerWords.containsKey(playerId)) {
            _playerWords[playerId] = [];
          }
          for (final word in newPlayerWords[playerId]!) {
            if (!_playerWords[playerId]!.contains(word)) {
              _playerWords[playerId]!.add(word);
            }
          }
        }
        
        debugPrint('🔄 Palabras sincronizadas (ronda $roundNumber)');
        notifyListeners();
      }
      
      for (final player in _players) {
        if (!_playerWords.containsKey(player.id)) {
          _playerWords[player.id] = [];
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('❌ No se pudieron cargar palabras desde BD: $e');
    }
  }

  /// Carga jugadores
  Future<void> _loadPlayers(String roomCode) async {
    try {
      final response = await _supabase
          .from('room_players')
          .select()
          .eq('room_code', roomCode);
      
      _players = (response as List)
          .map((p) => Player.fromJson(p as Map<String, dynamic>))
          .toList();
      debugPrint('👥 Jugadores cargados: ${_players.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error loading players: $e');
    }
  }

  /// Suscribe a actualizaciones
  void _subscribeToRoomUpdates(String roomCode) {
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    
    _loadPlayers(roomCode);
    
    _playersSubscription = _supabase
        .from('room_players')
        .stream(primaryKey: ['room_code', 'player_id'])
        .eq('room_code', roomCode)
        .listen((data) {
      try {
        final newPlayers = data.map((p) => Player.fromJson(p)).toList();
        
        // Usar _playersEqual para comparación limpia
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
    
    _playersRefreshTimer?.cancel();
    _playersRefreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentRoom?.code != roomCode) {
        timer.cancel();
        return;
      }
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
            debugPrint('▶️ Estado de sala cambiado a playing');
            if (!_isGameActive || _currentBoard == null || _currentBoard!.isEmpty) {
              debugPrint('📥 Cargando ronda para cliente...');
              _isGameActive = true;
              _isRoundBreak = false;
              _loadCurrentRound(roomCode);
            } else if (_isRoundBreak) {
              _isRoundBreak = false;
              notifyListeners();
            }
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
  }

  /// Carga estado de la sala
  Future<void> _loadRoomStatus(String roomCode) async {
    try {
      final response = await _supabase
          .from('game_rooms')
          .select()
          .eq('code', roomCode)
          .maybeSingle();
      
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
          if (retries > 0) {
            await Future.delayed(const Duration(milliseconds: 200));
          }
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
            (boardData as List).map((row) => 
              List<String>.from(row as List)
            )
          );
          debugPrint('📋 Tablero cargado: ${_currentBoard!.length}x${_currentBoard!.length}');
        }
        
        _isGameActive = true;
        
        final startedAt = DateTime.parse(roundData['started_at'] as String);
        final now = DateTime.now();
        final elapsed = now.difference(startedAt).inSeconds;
        final totalTime = GameConfig.boardSizes[_boardSize] ?? 60;
        _timeRemaining = (totalTime - elapsed).clamp(0, totalTime);
        
        debugPrint('⏱️ Tiempo restante: $_timeRemaining segundos');
        
        if (_timeRemaining == 0) {
          debugPrint('⏰ Tiempo terminado, finalizando ronda');
          _isGameActive = true;
          await _endRound();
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
  
  /// Convierte GameLanguage a string para la base de datos
  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.enUS:
        return 'en_US';
      case GameLanguage.enGB:
        return 'en_GB';
      case GameLanguage.fr:
        return 'fr';
      case GameLanguage.de:
        return 'de';
      case GameLanguage.ptBR:
        return 'pt_BR';
      case GameLanguage.ptPT:
        return 'pt_PT';
    }
  }

  /// Compara dos listas de jugadores para detectar cambios
  bool _playersEqual(List<Player> list1, List<Player> list2) {
    if (list1.length != list2.length) return false;
    
    // Comparar IDs, roles y nombres
    for (int i = 0; i < list1.length; i++) {
      final p1 = list1[i];
      final p2Found = list2.any((p) => 
        p.id == p1.id && 
        p.isHost == p1.isHost &&
        p.name == p1.name
      );
      if (!p2Found) return false;
    }
    
    return true;
  }

  /// Resetea el provider a su estado inicial
  void reset() {
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    _gameTimer?.cancel();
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
    _currentPlayerId = null;
    _roomCode = null;
    _currentWord = null;
    _foundWords.clear();
    _currentPath.clear();
    _visitedCells.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    _gameTimer?.cancel();
    super.dispose();
  }
}