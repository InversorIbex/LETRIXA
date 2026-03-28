# 📸 Guía para Avatares Personalizados

## 📁 Ubicación de los Avatares

Los avatares personalizados deben guardarse en esta carpeta:
```
boogle-app/assets/images/avatars/
```

## 📝 Formato Recomendado

- **Formato**: PNG (con transparencia) o SVG
- **Tamaño**: 512x512 píxeles (recomendado)
- **Tamaño mínimo**: 256x256 píxeles
- **Fondo**: Transparente (preferible)
- **Peso**: Máximo 200KB por imagen

## 🗂️ Estructura de Archivos

Crea la siguiente estructura:
```
boogle-app/assets/images/avatars/
  ├── avatar_1.png
  ├── avatar_2.png
  ├── avatar_3.png
  ├── ...
  └── avatar_n.png
```

## ⚙️ Configuración en pubspec.yaml

Una vez que agregues los avatares, asegúrate de que `pubspec.yaml` incluya:

```yaml
flutter:
  assets:
    - assets/images/
    - assets/images/avatars/  # Agregar esta línea
```

## 💻 Uso en el Código

Para usar avatares personalizados en lugar de emojis, modifica `home_screen.dart`:

```dart
// En lugar de emojis, usar rutas de imágenes
final List<String> _avatars = [
  'assets/images/avatars/avatar_1.png',
  'assets/images/avatars/avatar_2.png',
  // ...
];

// Mostrar con Image.asset en lugar de Text
Image.asset(
  avatar,
  width: 45,
  height: 45,
  fit: BoxFit.cover,
)
```

## 🎨 Alternativa: Usar URLs

Si prefieres cargar avatares desde internet, puedes usar URLs:

```dart
Image.network(
  avatarUrl,
  width: 45,
  height: 45,
  fit: BoxFit.cover,
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.person); // Fallback
  },
)
```

## 📦 Ejemplo de Implementación

1. Crea la carpeta `boogle-app/assets/images/avatars/`
2. Coloca tus imágenes de avatares allí
3. Actualiza `pubspec.yaml` para incluir la carpeta
4. Modifica `home_screen.dart` para usar `Image.asset` en lugar de emojis
5. Ejecuta `flutter pub get` y reconstruye la app






