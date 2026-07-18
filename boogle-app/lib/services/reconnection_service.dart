// services/reconnection_service.dart - VERSIÓN CON kDebugMode
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ReconnectionService {
  static StreamSubscription? _connectivitySubscription;
  static bool _isConnected = true;
  static final List<Function()> _reconnectionCallbacks = [];
  
  /// Log solo en modo debug
  static void _log(String message) {
    if (kDebugMode) {
      debugPrint('[ReconnectionService] $message');
    }
  }
  
  /// Inicializar monitoreo de conectividad
  static void initialize() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        final wasConnected = _isConnected;
        
        _isConnected = results.isNotEmpty && 
                       results.any((result) => result != ConnectivityResult.none);
        
        if (!wasConnected && _isConnected) {
          _log('✅ Conexión restaurada - Tipo(s): ${results.map((r) => r.name).join(", ")}');
          _executeReconnectionCallbacks();
        } else if (wasConnected && !_isConnected) {
          _log('❌ Conexión perdida');
        }
      },
    );
  }
  
  /// Registrar callback para ejecutar al reconectar
  static void addReconnectionCallback(Function() callback) {
    _reconnectionCallbacks.add(callback);
  }
  
  /// Remover callback específico
  static void removeReconnectionCallback(Function() callback) {
    _reconnectionCallbacks.remove(callback);
  }
  
  /// Ejecutar todos los callbacks de reconexión.
  ///
  /// Se itera sobre una COPIA: un callback puede reregistrarse a sí mismo (el
  /// del multijugador reabre sus streams, lo que vuelve a llamar a add/remove),
  /// y mutar la lista original durante un for-in normal lanzaría
  /// ConcurrentModificationError.
  static void _executeReconnectionCallbacks() {
    for (var callback in List.of(_reconnectionCallbacks)) {
      try {
        callback();
      } catch (e) {
        _log('❌ Error en callback de reconexión: $e');
      }
    }
  }
  
  /// Verificar si está conectado
  static bool get isConnected => _isConnected;
  
  /// Intentar reconectar a Supabase
  static Future<bool> reconnectToSupabase() async {
    try {
      final connectivityResults = await Connectivity().checkConnectivity();
      
      if (connectivityResults.isEmpty || 
          connectivityResults.every((result) => result == ConnectivityResult.none)) {
        _log('❌ Sin conectividad');
        return false;
      }
      
      _log('🔄 Intentando reconectar a Supabase...');
      
      await Supabase.instance.client
          .from('game_rooms')
          .select('code')
          .limit(1);
      
      _log('✅ Reconexión exitosa a Supabase');
      return true;
    } catch (e) {
      _log('❌ Error reconectando a Supabase: $e');
      return false;
    }
  }
  
  /// Verificar estado de conectividad actual
  static Future<bool> checkCurrentConnectivity() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.isNotEmpty && 
             results.any((result) => result != ConnectivityResult.none);
    } catch (e) {
      _log('❌ Error verificando conectividad: $e');
      return false;
    }
  }
  
  /// Obtener tipos de conexión actuales
  static Future<List<ConnectivityResult>> getCurrentConnectionTypes() async {
    try {
      return await Connectivity().checkConnectivity();
    } catch (e) {
      _log('❌ Error obteniendo tipos de conexión: $e');
      return [];
    }
  }
  
  /// Limpiar recursos
  static void dispose() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    _reconnectionCallbacks.clear();
  }
}