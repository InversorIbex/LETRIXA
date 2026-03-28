// services/room_cleanup_service.dart - VERSIÓN CORREGIDA
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoomCleanupService {
  static const int maxRoomAgeHours = 24;
  
  /// Eliminar salas antiguas (más de 24 horas)
  static Future<void> cleanupOldRooms() async {
    try {
      final cutoffTime = DateTime.now()
          .subtract(const Duration(hours: maxRoomAgeHours))
          .toIso8601String();
      
      debugPrint('🧹 Limpiando salas anteriores a: $cutoffTime');
      
      // Solo eliminar salas antiguas de game_rooms
      // Las rondas asociadas se eliminarán en cascada si tienes ON DELETE CASCADE
      final result = await Supabase.instance.client
          .from('game_rooms')
          .delete()
          .lt('created_at', cutoffTime);
      
          debugPrint('✅ Salas antiguas eliminadas: ${result.length} salas');
      
      // 🔧 OPCIONAL: Si game_rounds tiene room_id, puedes limpiar huérfanas
      // pero NO uses created_at que no existe en esa tabla
      try {
        await Supabase.instance.client
            .from('game_rounds')
            .delete()
            .not('room_id', 'in', '(SELECT id FROM game_rooms)');
        debugPrint('✅ Rondas huérfanas eliminadas');
      } catch (e) {
        debugPrint('ℹ️ No se pudieron limpiar rondas huérfanas (probablemente no necesario): $e');
      }
      
    } catch (e) {
      debugPrint('❌ Error limpiando salas: $e');
      // No lanzar error, solo loggear
    }
  }
  
  /// Verificar si una sala está expirada
  static Future<bool> isRoomExpired(String roomCode) async {
    try {
      final response = await Supabase.instance.client
          .from('game_rooms')
          .select('created_at')
          .eq('code', roomCode)
          .maybeSingle();
      
      if (response == null) {
        debugPrint('🔍 Sala $roomCode no existe');
        return true; // Sala no existe
      }
      
      final createdAt = DateTime.parse(response['created_at'] as String);
      final now = DateTime.now();
      final difference = now.difference(createdAt);
      
      final isExpired = difference.inHours >= maxRoomAgeHours;
      debugPrint('🔍 Sala $roomCode - Creada hace ${difference.inHours}h - Expirada: $isExpired');
      
      return isExpired;
    } catch (e) {
      debugPrint('❌ Error verificando expiración: $e');
      return true; // Por seguridad, considerar expirada si hay error
    }
  }
  
  /// Validar sala antes de unirse
  static Future<Map<String, dynamic>?> validateRoom(String roomCode) async {
    try {
      debugPrint('🔍 Validando sala: $roomCode');
      
      // Verificar si la sala existe
      final room = await Supabase.instance.client
          .from('game_rooms')
          .select()
          .eq('code', roomCode)
          .maybeSingle();
      
      if (room == null) {
        debugPrint('❌ Sala $roomCode no encontrada');
        throw Exception('Sala no encontrada');
      }
      
      debugPrint('✅ Sala encontrada - Status: ${room['status']}');
      
      // Verificar si está expirada
      final isExpired = await isRoomExpired(roomCode);
      if (isExpired) {
        debugPrint('🗑️ Sala $roomCode expirada, eliminando...');
        // Eliminar sala expirada
        await Supabase.instance.client
            .from('game_rooms')
            .delete()
            .eq('code', roomCode);
        
        throw Exception('Esta sala ha expirado (24h sin actividad)');
      }
      
      // Verificar si el juego ya comenzó
      if (room['status'] == 'playing' || room['status'] == 'finished') {
        debugPrint('❌ Sala $roomCode ya está ${room['status']}');
        throw Exception('Esta partida ya está en curso');
      }
      
      debugPrint('✅ Sala $roomCode válida para unirse');
      return room;
    } catch (e) {
      debugPrint('❌ Error validando sala: $e');
      rethrow;
    }
  }
}