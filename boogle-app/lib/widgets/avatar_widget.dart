import 'package:flutter/material.dart';

/// Widget reutilizable para mostrar avatares
/// Soporta tanto rutas de imágenes como emojis (para compatibilidad)
class AvatarWidget extends StatelessWidget {
  final String avatar;
  final double size;
  final bool showBorder;
  final Color? borderColor;
  final double borderWidth;

  const AvatarWidget({
    super.key,
    required this.avatar,
    this.size = 50,
    this.showBorder = false,
    this.borderColor,
    this.borderWidth = 2,
  });

  bool get _isImagePath => avatar.startsWith('assets/') || avatar.startsWith('http');

  @override
  Widget build(BuildContext context) {
    Widget avatarWidget;

    if (_isImagePath) {
      // Es una ruta de imagen
      if (avatar.startsWith('http')) {
        // URL de internet
        avatarWidget = Image.network(
          avatar,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.person, size: size * 0.7, color: Colors.grey);
          },
        );
      } else {
        // Asset local
        avatarWidget = Image.asset(
          avatar,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(Icons.person, size: size * 0.7, color: Colors.grey);
          },
        );
      }
    } else {
      // Es un emoji (compatibilidad con datos antiguos)
      avatarWidget = Text(
        avatar,
        style: TextStyle(fontSize: size * 0.6),
      );
    }

    if (showBorder) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor ?? Colors.white,
            width: borderWidth,
          ),
        ),
        child: ClipOval(child: avatarWidget),
      );
    }

    return ClipOval(child: avatarWidget);
  }
}






