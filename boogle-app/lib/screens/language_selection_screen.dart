import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/game_room.dart';


class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
              Color(0xFFf093fb),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  
                  // Logo
                  const Text(
                    'LETRIXA',
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Instrucción multiidioma
                  Column(
                    children: [
                      _buildInstructionText('Choose your language', 16),
                      _buildInstructionText('Elige tu idioma', 16),
                      _buildInstructionText('Choisissez votre langue', 14),
                      _buildInstructionText('Wählen Sie Ihre Sprache', 14),
                      _buildInstructionText('Escolha seu idioma', 14),
                    ],
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Selector de idiomas
                  _buildLanguageOptions(context),
                  
                  const SizedBox(height: 40),
                  
                  // Footer info
                  Text(
                    'You can change this later in settings\nPuedes cambiarlo después en ajustes',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionText(String text, double fontSize) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          color: Colors.white.withValues(alpha: 0.95),
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildLanguageOptions(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: GameLanguage.values.map((language) {
        return _buildLanguageCard(context, language);
      }).toList(),
    );
  }

  Widget _buildLanguageCard(BuildContext context, GameLanguage language) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          // DEBUG: Ver qué está pasando
          if (kDebugMode) {
            debugPrint('🌍 Idioma seleccionado: ${language.displayName}');
          }
          
          // Capturar authProvider ANTES del async
          final authProvider = context.read<AuthProvider>();
          
          // Guardar idioma seleccionado
          await authProvider.setLanguage(language);
          
          if (kDebugMode) {
            debugPrint('✅ Idioma guardado en AuthProvider: ${authProvider.language?.displayName}');
            debugPrint('➡️ Navegando a GDPR Screen (/gdpr)');  // 🔧 CORREGIDO
          }
          
          // 🔧 CORREGIDO: Navegar a GDPR (NO directamente a welcome)
          if (context.mounted) {
            Navigator.pushReplacementNamed(context, '/gdpr');  // ← CAMBIO AQUÍ
          }
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 100,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.25),
                Colors.white.withValues(alpha: 0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bandera
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  language.flag,
                  style: const TextStyle(
                    fontSize: 40,
                    height: 1,
                  ),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Nombre del idioma
              Text(
                language.displayName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}