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
  final Map<String, List<String>> _playerWords = {};
  final Map<String, int> _playerScores = {};
  StreamSubscription? _playersSubscription;
  StreamSubscription? _roomSubscription;
  Timer? _playersRefreshTimer;
  Timer? _gameTimer;

  GameRoom? get currentRoom => _currentRoom;
  List<Player> get players => _players;
  int get currentRound => _currentRound;
  List<List<String>>? get currentBoard => _currentBoard;
  int get boardSize => _boardSize;
  int get timeRemaining => _timeRemaining;
  bool get isGameActive => _isGameActive;
  bool get isRoundBreak => _isRoundBreak;
  bool get isGameFinished => _isGameFinished;
  Map<String, List<String>> get playerWords => _playerWords;
  Map<String, int> get playerScores => _playerScores;

  /// Limpia partidas antiguas o terminadas (más de 1 hora)
  Future<void> _cleanupOldRooms() async {
    try {
      final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1)).toIso8601String();
      
      // Eliminar partidas terminadas
      await Supabase.instance.client
          .from('game_rooms')
          .delete()
          .eq('status', 'finished');
      
      // Eliminar partidas antiguas (más de 1 hora)
      await Supabase.instance.client
          .from('game_rooms')
          .delete()
          .lt('created_at', oneHourAgo);
      
      debugPrint('Limpieza de partidas antiguas completada');
    } catch (e) {
      debugPrint('Error al limpiar partidas antiguas: $e');
    }
  }

  /// Crea una nueva sala de juego
  Future<String> createRoom(String hostName, String hostAvatar, int boardSize, String hostId, {GameLanguage language = GameLanguage.es}) async {
    // Limpiar partidas antiguas antes de crear una nueva
    _cleanupOldRooms();
    
    _boardSize = boardSize;
    
    String roomCode = _generateRoomCode();
    int attempts = 0;
    const maxAttempts = 10;
    
    // Intentar crear una sala con un código único
    while (attempts < maxAttempts) {
      try {
        // Verificar si el código ya existe
        final existing = await Supabase.instance.client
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
      await Supabase.instance.client.from('game_rooms').insert({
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
        await Supabase.instance.client.from('game_rooms').insert({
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
    await Supabase.instance.client.from('room_players').insert({
      'room_code': roomCode,
      'player_id': _currentRoom!.hostId,
      'player_name': hostName,
      'player_avatar': hostAvatar,
      'is_host': true,
    });

    // Cargar jugadores iniciales después de insertar el host
    await _loadPlayers(roomCode);

    // Suscribirse a cambios en tiempo real
    _subscribeToRoomUpdates(roomCode);

    notifyListeners();
    return roomCode;
  }

  /// Se une a una sala existente
  Future<void> joinRoom(String roomCode, String playerName, String playerAvatar) async {
    final playerId = DateTime.now().millisecondsSinceEpoch.toString();
    
    // Verificar que la sala existe
    final response = await Supabase.instance.client
        .from('game_rooms')
        .select()
        .eq('code', roomCode)
        .single();

    _currentRoom = GameRoom.fromJson(response);
    _boardSize = _currentRoom!.boardSize;

    // Si el juego ya está en curso, cargar el estado actual
    if (_currentRoom!.status == RoomStatus.playing) {
      await _loadCurrentRound(roomCode);
    }

    // Agregar jugador a la sala
    await Supabase.instance.client.from('room_players').insert({
      'room_code': roomCode,
      'player_id': playerId,
      'player_name': playerName,
      'player_avatar': playerAvatar,
    });

    _subscribeToRoomUpdates(roomCode);
    notifyListeners();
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
      
      // Insertar ronda en Supabase PRIMERO (para que esté disponible cuando cambie el estado)
      await Supabase.instance.client.from('game_rounds').insert({
        'room_code': _currentRoom!.code,
        'round_number': _currentRound,
        'board': _currentBoard,
        'started_at': startedAt,
      });

      // Luego actualizar estado en Supabase (esto notificará inmediatamente a otros jugadores)
      // El orden es importante: primero la ronda, luego el estado
      await Supabase.instance.client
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
      debugPrint('Error al iniciar juego: $e');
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

    // Insertar la nueva ronda (sin player_words porque la columna no existe)
    await Supabase.instance.client.from('game_rounds').insert({
      'room_code': _currentRoom!.code,
      'round_number': _currentRound,
      'board': _currentBoard,
      'started_at': startedAt,
    });

    // No esperar - la ronda debe estar disponible inmediatamente
    notifyListeners();
    _startTimer();
  }

  /// Inicia el temporizador
  void _startTimer() {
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
    
    // Calcular puntuaciones de la ronda (las palabras ya están en memoria local)
    _playerWords.forEach((playerId, words) {
      int roundScore = 0;
      for (final word in words) {
        roundScore += GameService.calculateScore(word);
      }
      _playerScores[playerId] = (_playerScores[playerId] ?? 0) + roundScore;
    });

    if (_currentRound < GameConfig.maxRounds) {
      // Entrar en descanso, no iniciar automáticamente
      _isRoundBreak = true;
      // NO limpiar palabras todavía, se necesitan para mostrar en la pantalla de descanso
      debugPrint('Ronda $_currentRound terminada. Entrando en descanso. Palabras: ${_playerWords.map((k, v) => MapEntry(k, v.length))}');
      
      // Notificar inmediatamente para que todos vean la pantalla de descanso
      notifyListeners();
    } else {
      // Última ronda, finalizar juego
      debugPrint('Última ronda terminada. Finalizando juego.');
      await _endGame();
    }
  }

  /// Continúa a la siguiente ronda (llamado por el host)
  Future<void> continueToNextRound() async {
    if (_currentRound < GameConfig.maxRounds && _isRoundBreak) {
      debugPrint('Host continuando a ronda ${_currentRound + 1}');
      _isRoundBreak = false;
      _currentRound++;
      
      // Limpiar palabras de la ronda anterior antes de iniciar la nueva
      _playerWords.clear();
      
      // Notificar a otros jugadores actualizando el estado PRIMERO
      await Supabase.instance.client
          .from('game_rooms')
          .update({'status': 'playing'})
          .eq('code', _currentRoom!.code);
      
      await _startRound();
      
      notifyListeners();
    }
  }

  /// Finaliza la partida (método privado, llamado internamente)
  Future<void> _endGame() async {
    if (_isGameFinished) return; // Ya terminado
    
    _gameTimer?.cancel();
    _isTimerRunning = false;
    _isGameActive = false;
    _isGameFinished = true;
    _isRoundBreak = false;
    
    // Cargar todas las palabras de todas las rondas antes de finalizar
    if (_currentRoom != null) {
      // Limpiar palabras actuales para cargar todas desde BD
      _playerWords.clear();
      
      // Cargar palabras de todas las rondas (se fusionarán automáticamente)
      for (int round = 1; round <= _currentRound; round++) {
        await loadPlayerWords(_currentRoom!.code, round);
      }
      
      debugPrint('Palabras finales después de cargar todas las rondas: ${_playerWords.map((k, v) => MapEntry(k, v.length))}');
      
      // Guardar estadísticas para todos los jugadores
      await _saveGameStats();
    }
    
    await Supabase.instance.client
        .from('game_rooms')
        .update({'status': 'finished'})
        .eq('code', _currentRoom!.code);
    
    // Programar limpieza de la partida después de 1 hora
    Future.delayed(const Duration(hours: 1), () {
      _cleanupOldRooms();
    });
    
    notifyListeners();
  }
  
  /// Guarda las estadísticas de la partida para todos los jugadores
  Future<void> _saveGameStats() async {
    try {
      // Determinar el ganador
      final sortedPlayers = List.from(_players)
        ..sort((a, b) {
          final scoreA = _playerScores[a.id] ?? 0;
          final scoreB = _playerScores[b.id] ?? 0;
          return scoreB.compareTo(scoreA);
        });
      
      final winner = sortedPlayers.isNotEmpty ? sortedPlayers.first : null;
      
      // Guardar estadísticas para cada jugador
      for (final player in _players) {
        final playerWords = _playerWords[player.id] ?? [];
        final playerScore = _playerScores[player.id] ?? 0;
        final won = winner != null && winner.id == player.id;
        
        // Guardar usando el servicio de estadísticas
        await StatsService.saveGame(
          won: won,
          words: playerWords,
          totalScore: playerScore,
        );
      }
      
      debugPrint('Estadísticas guardadas para ${_players.length} jugadores');
    } catch (e) {
      debugPrint('Error guardando estadísticas: $e');
    }
  }
  
  /// Finaliza la partida (método público, llamado por el host)
  Future<void> endGame() async {
    await _endGame();
  }

  /// Agrega una palabra encontrada por el jugador
  Future<void> addPlayerWord(String playerId, String word) async {
    if (_currentRoom == null) return;
    
    // Verificar que no esté duplicada localmente
    if (!_playerWords.containsKey(playerId)) {
      _playerWords[playerId] = [];
    }
    if (_playerWords[playerId]!.contains(word.toUpperCase())) {
      return; // Ya existe localmente
    }
    
    // Actualizar localmente primero
    _playerWords[playerId]!.add(word.toUpperCase());
    notifyListeners();
    
    // Intentar guardar en Supabase usando una tabla player_words
    // Si la tabla no existe, solo se mantendrá localmente
    try {
      await Supabase.instance.client.from('player_words').insert({
        'room_code': _currentRoom!.code,
        'round_number': _currentRound,
        'player_id': playerId,
        'word': word.toUpperCase(),
        'found_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Si la tabla no existe o hay error (duplicado, etc), solo mantener localmente
      if (e.toString().contains('duplicate') || e.toString().contains('23505')) {
        // Palabra ya existe en BD, está bien
        debugPrint('Palabra ya existe en BD: $word');
      } else {
        debugPrint('No se pudo guardar palabra en BD: $e');
      }
      // Continuar - las palabras se mantienen localmente
    }
  }
  
  /// Carga las palabras de todos los jugadores desde Supabase
  Future<void> loadPlayerWords(String roomCode, int roundNumber) async {
    try {
      // Intentar cargar desde la tabla player_words
      final response = await Supabase.instance.client
          .from('player_words')
          .select('player_id, word')
          .eq('room_code', roomCode)
          .eq('round_number', roundNumber);
      
      // Agrupar palabras por jugador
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
      
      // Actualizar solo si hay cambios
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
      
      // Siempre actualizar si hay palabras nuevas (para sincronización en tiempo real)
      if (newPlayerWords.isNotEmpty || hasChanges) {
        // Fusionar palabras: mantener las locales y agregar las de BD
        for (final playerId in newPlayerWords.keys) {
          if (!_playerWords.containsKey(playerId)) {
            _playerWords[playerId] = [];
          }
          // Agregar palabras de BD que no estén ya en local
          for (final word in newPlayerWords[playerId]!) {
            if (!_playerWords[playerId]!.contains(word)) {
              _playerWords[playerId]!.add(word);
            }
          }
        }
        
        debugPrint('Palabras sincronizadas (ronda $roundNumber): ${_playerWords.map((k, v) => MapEntry(k, v.length))}');
        notifyListeners();
      }
      
      // Asegurar que todos los jugadores tengan una entrada (aunque esté vacía)
      for (final player in _players) {
        if (!_playerWords.containsKey(player.id)) {
          _playerWords[player.id] = [];
        }
      }
      notifyListeners();
    } catch (e) {
      // Si la tabla no existe, las palabras se mantienen solo localmente
      debugPrint('No se pudieron cargar palabras desde BD (tabla puede no existir): $e');
      // No hacer nada - las palabras se mantienen solo localmente
    }
  }

  /// Carga los jugadores actuales de la sala
  Future<void> _loadPlayers(String roomCode) async {
    try {
      final response = await Supabase.instance.client
          .from('room_players')
          .select()
          .eq('room_code', roomCode);
      
      _players = (response as List)
          .map((p) => Player.fromJson(p as Map<String, dynamic>))
          .toList();
      debugPrint('Jugadores cargados: ${_players.length} para sala $roomCode');
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading players: $e');
    }
  }

  /// Suscribe a actualizaciones de la sala en tiempo real
  void _subscribeToRoomUpdates(String roomCode) {
    // Cancelar suscripciones anteriores si existen
    _playersSubscription?.cancel();
    _roomSubscription?.cancel();
    _playersRefreshTimer?.cancel();
    
    // Cargar jugadores iniciales
    _loadPlayers(roomCode);
    
    // Suscribirse a cambios en jugadores
    _playersSubscription = Supabase.instance.client
        .from('room_players')
        .stream(primaryKey: ['room_code', 'player_id'])
        .eq('room_code', roomCode)
        .listen((data) {
      try {
        final newPlayers = data.map((p) => Player.fromJson(p)).toList();
        
        // Solo actualizar si hay cambios reales
        if (newPlayers.length != _players.length || 
            !newPlayers.every((p) => _players.any((existing) => existing.id == p.id))) {
          _players = newPlayers;
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Error procesando stream de jugadores: $e');
      }
    }, onError: (error) {
      debugPrint('Error en stream de jugadores: $error');
      // No hacer nada en caso de error, el timer periódico lo manejará
    }, cancelOnError: false);
    
    // Actualización periódica como respaldo (cada 5 segundos, menos agresivo)
    _playersRefreshTimer?.cancel();
    _playersRefreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_currentRoom?.code != roomCode) {
        timer.cancel();
        return;
      }
      // Solo actualizar si no hay errores recientes
      _loadPlayers(roomCode);
    });

    // Suscribirse a cambios en el estado de la sala
    _roomSubscription = Supabase.instance.client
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
            // El juego ha comenzado
            debugPrint('Estado de sala cambiado a playing - cargando ronda inmediatamente');
            if (!_isGameActive || _currentBoard == null || _currentBoard!.isEmpty) {
              // Para jugadores que no iniciaron el juego, cargar la ronda INMEDIATAMENTE
              debugPrint('Cargando ronda para cliente desde stream...');
              _isGameActive = true;
              _isRoundBreak = false; // Asegurar que no esté en descanso
              
              // Cargar la ronda inmediatamente SIN esperar (sin .then)
              _loadCurrentRound(roomCode);
            } else if (_isRoundBreak) {
              // Si estaba en descanso y el juego continúa, salir del descanso
              _isRoundBreak = false;
              notifyListeners();
            }
          } else if (status == 'finished') {
            // El juego ha terminado
            debugPrint('Estado de sala cambiado a finished - finalizando juego');
            if (!_isGameFinished) {
              _endGame();
            }
          }
          
          notifyListeners();
        }
      } catch (e) {
        debugPrint('Error procesando stream de sala: $e');
      }
    }, onError: (error) {
      debugPrint('Error en stream de sala: $error');
      // Intentar recargar manualmente el estado de la sala
      _loadRoomStatus(roomCode);
    }, cancelOnError: false);
  }

  /// Carga el estado de la sala
  Future<void> _loadRoomStatus(String roomCode) async {
    try {
      final response = await Supabase.instance.client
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
      debugPrint('Error cargando estado de sala: $e');
    }
  }

  /// Carga la ronda actual desde la base de datos (método público para clientes)
  Future<void> loadCurrentRoundForClient(String roomCode) async {
    await _loadCurrentRound(roomCode);
  }

  /// Carga la ronda actual desde la base de datos
  Future<void> _loadCurrentRound(String roomCode) async {
    try {
      debugPrint('Cargando ronda para sala $roomCode');
      
      // Intentar cargar la ronda con retry más agresivo
      Map<String, dynamic>? roundData;
      int retries = 5; // Más intentos
      
      while (retries > 0 && roundData == null) {
        try {
          final response = await Supabase.instance.client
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
          debugPrint('Intento de carga falló, reintentando... ($retries restantes)');
          retries--;
          if (retries > 0) {
            // Delay más corto para respuesta más rápida
            await Future.delayed(const Duration(milliseconds: 200));
          }
        }
      }

      if (roundData != null) {
        _currentRound = roundData['round_number'] as int? ?? 1;
        
        // Configurar el idioma del diccionario si la sala existe
        if (_currentRoom != null) {
          DictionaryService.setLanguage(_currentRoom!.language);
          await DictionaryService.initializeLanguage(_currentRoom!.language);
        }
        
        // Parsear el tablero inmediatamente
        final boardData = roundData['board'];
        if (boardData != null) {
          _currentBoard = List<List<String>>.from(
            (boardData as List).map((row) => 
              List<String>.from(row as List)
            )
          );
          debugPrint('Tablero cargado: ${_currentBoard!.length}x${_currentBoard!.length}');
        }
        
        _isGameActive = true;
        
        // Calcular tiempo restante basado en el timestamp de inicio
        final startedAt = DateTime.parse(roundData['started_at'] as String);
        final now = DateTime.now();
        final elapsed = now.difference(startedAt).inSeconds;
        final totalTime = GameConfig.boardSizes[_boardSize] ?? 60;
        _timeRemaining = (totalTime - elapsed).clamp(0, totalTime);
        
        debugPrint('Tiempo restante calculado: $_timeRemaining segundos (elapsed: $elapsed, total: $totalTime)');
        
        // Si el tiempo ya terminó, finalizar la ronda inmediatamente
        if (_timeRemaining == 0) {
          debugPrint('Tiempo ya terminado, finalizando ronda inmediatamente');
          _isGameActive = true; // Asegurar que el juego esté activo para poder finalizar
          await _endRound();
          return; // No continuar con el timer
        }
        
        // Cargar palabras de todos los jugadores para esta ronda (aunque no haga nada)
        await loadPlayerWords(roomCode, _currentRound);
        
        // Notificar inmediatamente para que la UI se actualice
        notifyListeners();
        
        // Iniciar timer inmediatamente para sincronización
        if (_timeRemaining > 0 && _isGameActive && !_isRoundBreak) {
          // Iniciar timer sin delay para mejor sincronización
          _startTimer();
        }
      } else {
        debugPrint('No se encontró ronda para sala $roomCode después de $retries intentos');
      }
    } catch (e) {
      debugPrint('Error loading round: $e');
      // Reintentar después de un delay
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
    // Generar un código de 6 caracteres usando un generador aleatorio más robusto
    return List.generate(6, (i) => chars[random.nextInt(chars.length)]).join();
  }
  
  static String _languageToString(GameLanguage language) {
    switch (language) {
      case GameLanguage.es:
        return 'es';
      case GameLanguage.en:
        return 'en';
      case GameLanguage.fr:
        return 'fr';
    }
  }

  /// Compara dos listas de jugadores para ver si son iguales
  bool _playersEqual(List<Player> list1, List<Player> list2) {
    if (list1.length != list2.length) return false;
    final ids1 = list1.map((p) => p.id).toSet();
    final ids2 = list2.map((p) => p.id).toSet();
    return ids1.length == ids2.length && ids1.containsAll(ids2);
  }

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
    _playerWords.clear();
    _playerScores.clear();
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

