import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/app_localizations.dart';
import '../utils/legal_content.dart';
import '../models/game_room.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = GameLanguage.fromLocale(Localizations.localeOf(context));
    final sections = LegalContent.terms(lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).termsConditions),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < sections.length; i++) ...[
              _buildSection(
                sections[i][0],
                sections[i][1],
                isDate: i == 0,
              ),
              if (i == 0) const SizedBox(height: 24),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content, {bool isDate = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isDate ? 14 : 18,
            fontWeight: FontWeight.bold,
            color: isDate ? Colors.grey.shade700 : const Color(0xFF2D3748),
          ),
        ),
        if (content.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color(0xFF4A5568),
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }
}
