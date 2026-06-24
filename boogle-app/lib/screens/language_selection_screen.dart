import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../utils/constants.dart';
import '../widgets/language_picker_sheet.dart';


class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradientFor(context),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 48),

                  // Logo de marca
                  Image.asset(
                    'assets/images/letrixa_logo.png',
                    height: 96,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 8),

                  // Mascota Letri (sustituye al icono del mundo)
                  Image.asset(
                    'assets/images/letri/LETRI_HAPPY.webp',
                    height: 110,
                    fit: BoxFit.contain,
                  ),

                  const SizedBox(height: 28),

                  // Instrucción multiidioma
                  Column(
                    children: [
                      _buildInstructionText('Choose your language', 16),
                      _buildInstructionText('Elige tu idioma', 16),
                      _buildInstructionText('Choisissez votre langue', 14),
                      _buildInstructionText('Wählen Sie Ihre Sprache', 14),
                      _buildInstructionText('Scegli la tua lingua', 14),
                      _buildInstructionText('Escolha seu idioma', 14),
                      _buildInstructionText('Wybierz swój język', 14),
                      _buildInstructionText('Dilini seç', 14),
                      _buildInstructionText('Pilih bahasamu', 14),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Botón que abre el selector "molón"
                  _buildPickerButton(context),

                  const SizedBox(height: 32),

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

  Widget _buildPickerButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => _openPicker(context),
      icon: const Icon(Icons.translate_rounded, size: 24),
      label: const Text(
        'Choose · Elige',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.accent,
        padding: const EdgeInsets.symmetric(vertical: 18),
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final picked = await LanguagePickerSheet.show(
      context,
      current: authProvider.language,
    );

    if (picked == null) return;

    if (kDebugMode) {
      debugPrint('🌍 Idioma seleccionado: ${picked.displayName}');
    }

    await authProvider.setLanguage(picked);

    if (kDebugMode) {
      debugPrint('✅ Idioma guardado: ${picked.displayName} → navegando a /gdpr');
    }

    if (context.mounted) {
      Navigator.pushReplacementNamed(context, '/gdpr');
    }
  }
}
