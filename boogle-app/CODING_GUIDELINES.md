# CODING_GUIDELINES

## Convenciones de nomenclatura

### Análisis

- Archivos en `snake_case.dart`.
- Clases en `PascalCase`.
- Miembros privados con prefijo `_`.
- Enums en `PascalCase` y valores en `camelCase`.
- Services actuales con métodos `static` y sin instancia.

### Estado Actual

✅ Convención de nombres mayormente consistente

⚠️ Comentarios de versión y código legado generan ruido (`VERSIÓN CORREGIDA`, `TODO` antiguos)

### Recomendaciones

1. Mantener `snake_case` para archivo y `PascalCase` para clases sin excepciones.
2. Limitar comentarios de “versión” y mover historial a git.
3. Normalizar sufijos: `*_screen.dart`, `*_service.dart`, `*_provider.dart`, `*_widget.dart`.

## Patrones de código obligatorios

### Análisis

- Patrón dominante en UI: `StatefulWidget` + `setState`.
- Provider para estado global de sesión y multijugador.
- Control de errores con `try/catch`, `debugPrint`, y checks `mounted` tras `await`.
- Métodos async extensivos en pantallas.

### Estado Actual

✅ Hay checks `mounted` en varios flujos async de UI

⚠️ Hay `print()` y `debugPrint()` mezclados sin estrategia de logging

⚠️ Existen métodos y `build()` muy largos en múltiples pantallas

### Recomendaciones

1. Usar solo `debugPrint` o un logger centralizado por nivel (`info/warn/error`).
2. Obligar separación: UI (presentación) vs lógica (service/controller).
3. Limitar `build()` a composición de widgets; mover lógica a métodos auxiliares o view-model.

## Cómo crear nuevos screens

### Análisis

- Flujo actual depende de `onGenerateRoute` en `main.dart`.
- Pantallas complejas mezclan render, estado, navegación, audio/hápticos y stats.

### Estado Actual

✅ Sistema de rutas centralizado

⚠️ Riesgo de incoherencias en strings de ruta

### Recomendaciones

1. Registrar ruta en `main.dart` con constante de ruta para evitar typos.
2. Mantener la pantalla en <300 líneas; dividir en subwidgets.
3. Inyectar dependencias (provider/service) al inicio y no repetir lecturas en múltiples callbacks.

## Cómo crear nuevos services

### Análisis

- Todos los services actuales son estáticos.
- No hay interfaz/contrato explícito.

### Estado Actual

✅ API de servicios simple de consumir

⚠️ Testabilidad baja y acoplamiento alto

### Recomendaciones

1. Para nuevos módulos críticos, preferir clase instanciable + interfaz.
2. Si se mantiene static style, documentar claves de persistencia y side effects.
3. No mezclar acceso a UI (`BuildContext`) dentro de services de dominio.

## Cómo añadir traducciones

### Análisis

- JSON en `lib/l10n/` con prefijo `app_*.json`.
- Sistema activo: `lib/utils/app_localizations.dart` carga JSON manualmente.
- Existe archivo generado `lib/l10n/app_localizations.dart` no alineado con el runtime actual.

### Estado Actual

✅ 7 idiomas cargados en `main.dart`

❌ Traducciones faltantes detectadas: `availableWords`, `boardSize`, `foundWords`

❌ `app_es.json` tiene faltantes respecto al baseline `app_en_GB.json`

### Recomendaciones

1. Añadir la key en `app_en_GB.json` primero y replicar en los demás JSON.
2. Ejecutar un check automático de claves faltantes en CI.
3. Eliminar uno de los dos sistemas i18n para evitar imports cruzados.

## Qué NO hacer (anti-patrones)

### Análisis

- Hardcode de secrets y exposición de `.env` en assets.
- Rutas hardcodeadas sin constantes.
- IDs de logros no existentes llamados desde screens.
- Lógica de negocio dentro de `build()`/pantallas monolíticas.

### Estado Actual

❌ Anti-patrones presentes en el estado actual

### Recomendaciones

1. No subir secrets a código ni empaquetar `.env` en builds.
2. No usar strings mágicos para rutas o IDs de logros.
3. No añadir nuevas pantallas gigantes; dividir por feature widgets.
