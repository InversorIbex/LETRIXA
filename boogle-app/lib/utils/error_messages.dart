/// Mensajes de error amigables para el usuario
class ErrorMessages {
  // Errores de conexión
  static const String connectionError = 'No se pudo conectar al servidor. Verifica tu conexión a internet.';
  static const String timeoutError = 'La conexión tardó demasiado. Intenta de nuevo.';
  
  // Errores de sala
  static const String roomNotFound = 'La sala no existe o ya fue cerrada.';
  static const String roomFull = 'La sala está llena. Intenta unirte a otra.';
  static const String roomAlreadyStarted = 'La partida ya comenzó. No puedes unirte ahora.';
  static const String invalidRoomCode = 'El código de sala no es válido.';
  
  // Errores de juego
  static const String gameNotStarted = 'El juego aún no ha comenzado.';
  static const String gameAlreadyFinished = 'Esta partida ya terminó.';
  static const String boardNotReady = 'El tablero aún no está listo. Espera un momento.';
  
  // Errores de validación
  static const String invalidWord = 'Esta palabra no es válida.';
  static const String wordTooShort = 'La palabra debe tener al menos 3 letras.';
  static const String wordAlreadyFound = 'Ya encontraste esta palabra.';
  
  // Errores generales
  static const String unknownError = 'Ocurrió un error inesperado. Intenta de nuevo.';
  static const String tryAgain = 'Algo salió mal. Intenta de nuevo.';
  
  /// Convierte un error técnico en un mensaje amigable
  static String getFriendlyMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('connection') || 
        errorString.contains('network') ||
        errorString.contains('socket')) {
      return connectionError;
    }
    
    if (errorString.contains('timeout') || 
        errorString.contains('timed out')) {
      return timeoutError;
    }
    
    if (errorString.contains('not found') || 
        errorString.contains('no existe')) {
      return roomNotFound;
    }
    
    if (errorString.contains('duplicate') || 
        errorString.contains('23505')) {
      return 'Este código ya está en uso. Intenta crear otra sala.';
    }
    
    if (errorString.contains('unauthorized') || 
        errorString.contains('permission')) {
      return 'No tienes permiso para realizar esta acción.';
    }
    
    return unknownError;
  }
}






