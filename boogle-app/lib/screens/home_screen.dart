import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/tutorial_service.dart';
import '../utils/constants.dart';
import '../widgets/avatar_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _motivationalPhrase = '';

  // 🎯 Banco de 100 frases motivacionales
  final List<String> _phrases = [
    'Ejercita tu mente mientras te diviertes',
    'Cada palabra encontrada es un logro',
    'Mejora tu vocabulario jugando',
    'Desafía tu cerebro con nuevas palabras',
    'La práctica hace al maestro',
    'Entrena tu agilidad mental',
    'Descubre palabras ocultas en cada partida',
    'Mantén tu mente activa y saludable',
    'El juego perfecto para estimular tu cerebro',
    'Amplía tu vocabulario diariamente',
    'Diversión que ejercita tu mente',
    'Cada juego es una nueva aventura',
    'Palabras que desafían tu intelecto',
    'Fortalece tus habilidades lingüísticas',
    'El poder de las palabras en tus manos',
    'Conecta letras, conecta neuronas',
    'Tu cerebro te lo agradecerá',
    'Aprende jugando cada día',
    'La mejor gimnasia para tu cerebro',
    'Palabras que te hacen pensar',
    'Estimula tu creatividad verbal',
    'El reto perfecto para tu mente',
    'Cada partida te hace más inteligente',
    'Descubre el poder de tu vocabulario',
    'Entrena como un campeón de palabras',
    'La diversión nunca había sido tan inteligente',
    'Desarrolla tu agilidad mental',
    'Palabras que transforman tu cerebro',
    'El juego que te hace más listo',
    'Vocabulario ilimitado, diversión infinita',
    'Cada letra cuenta, cada palabra importa',
    'Desafía tus límites lingüísticos',
    'La mejor manera de ejercitar tu mente',
    'Palabras ocultas, beneficios visibles',
    'Tu entrenamiento cerebral diario',
    'Conecta con el poder de las palabras',
    'Mejora tu concentración jugando',
    'El cerebro es como un músculo, entrénalo',
    'Palabras que dan vida a tu mente',
    'Cada juego te hace más sabio',
    'La aventura lingüística comienza aquí',
    'Fortalece tu memoria con cada palabra',
    'El juego inteligente para gente inteligente',
    'Descubre tesoros escondidos en las letras',
    'Tu mente merece este entrenamiento',
    'Palabras que expanden tu horizonte',
    'El reto diario de tu cerebro',
    'Estimula tu materia gris',
    'Cada palabra es una victoria',
    'La gimnasia mental más divertida',
    'Vocabulario rico, mente rica',
    'Entrena, juega, aprende, repite',
    'El poder del lenguaje a tu alcance',
    'Desafía tu cerebro, supera tus límites',
    'Palabras que alimentan tu intelecto',
    'La mejor inversión es en tu mente',
    'Cada letra es una oportunidad',
    'Desarrolla tu potencial lingüístico',
    'El juego que nunca deja de enseñar',
    'Palabras escondidas, habilidades reveladas',
    'Tu cerebro te pide más palabras',
    'La diversión inteligente está aquí',
    'Entrena tu mente, encuentra palabras',
    'Cada partida es un paso adelante',
    'El vocabulario es poder',
    'Desafía tu mente cada día',
    'Palabras que construyen tu futuro',
    'La agilidad mental empieza aquí',
    'Cada juego fortalece tu cerebro',
    'Descubre el placer de pensar',
    'Tu mente es un tesoro, cuídala',
    'Palabras ocultas, mente brillante',
    'El entrenamiento perfecto para tu cerebro',
    'Cada palabra cuenta una historia',
    'Estimula tu inteligencia verbal',
    'El reto que te hace crecer',
    'Palabras que despiertan tu mente',
    'Tu gimnasio mental favorito',
    'Cada letra es una nueva posibilidad',
    'Desarrolla tu creatividad lingüística',
    'El juego que ejercita tu cerebro',
    'Palabras que te hacen pensar diferente',
    'La mejor manera de mantener tu mente activa',
    'Cada partida es un entrenamiento',
    'Descubre palabras, descubre tu potencial',
    'Tu cerebro merece este desafío',
    'Palabras que expanden tu mente',
    'El juego inteligente por excelencia',
    'Entrena tu cerebro mientras juegas',
    'Cada palabra es un logro personal',
    'La diversión que te hace más inteligente',
    'Estimula tus neuronas cada día',
    'Palabras ocultas, beneficios comprobados',
    'Tu entrenador cerebral de bolsillo',
    'Cada juego es una oportunidad de aprender',
    'Descubre el poder de tu mente',
    'Palabras que transforman tu día',
    'El cerebro necesita ejercicio, ¡aquí está!',
    'Cada letra es un paso hacia la victoria',
  ];

  @override
  void initState() {
    super.initState();
    _setDailyPhrase();
  }

  void _setDailyPhrase() {
    // Usar el día del año para seleccionar una frase
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    final index = dayOfYear % _phrases.length;
    setState(() {
      _motivationalPhrase = _phrases[index];
    });
  }

  Future<void> _showTutorial() async {
    await TutorialService.resetTutorial();
    if (mounted) {
      // Reiniciar la app para mostrar el tutorial
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/tutorial',
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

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
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Hola, ${authProvider.playerName ?? "Jugador"}!',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Selecciona un modo de juego',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        // Botón de tutorial
                        IconButton(
                          onPressed: _showTutorial,
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.help_outline,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: AvatarWidget(
                            avatar: authProvider.avatar ?? 'avatar1',
                            size: 50,
                            showBorder: false,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Logo con frase motivacional
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'LETRIXA',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _motivationalPhrase,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Botones de juego
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Modo Práctica
                      _buildGameModeButton(
                        context: context,
                        title: 'Modo Práctica',
                        subtitle: 'Juega solo y mejora tus habilidades',
                        icon: Icons.sports_esports,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.accent,
                          ],
                        ),
                        onTap: () => Navigator.pushNamed(context, '/practice'),
                      ),

                      const SizedBox(height: 16),

                      // Multijugador
                      _buildGameModeButton(
                        context: context,
                        title: 'Multijugador',
                        subtitle: 'Compite con otros jugadores',
                        icon: Icons.people,
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade400,
                            Colors.teal.shade500,
                          ],
                        ),
                        onTap: () => Navigator.pushNamed(context, '/create'),
                      ),

                      const SizedBox(height: 16),

                      // Reto Diario (CAMBIO AQUÍ)
                      _buildGameModeButton(
                        context: context,
                        title: 'Reto Diario',
                        subtitle: 'Desafío nuevo cada día',
                        icon: Icons.emoji_events,
                        gradient: LinearGradient(
                          colors: [
                            Colors.orange.shade400,
                            Colors.deepOrange.shade600,
                          ],
                        ),
                        onTap: () {
                          // Cambiar a la pestaña del reto diario
                          final mainScreen = context.findAncestorStateOfType<State>();
                          if (mainScreen != null) {
                            // Usar callback para cambiar de pestaña
                            Navigator.of(context).popUntil((route) => route.isFirst);
                            Navigator.of(context).pushReplacementNamed('/daily-challenge');
                          }
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Footer
                Text(
                  'v1.0.0',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGameModeButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return Container(
      width: double.infinity,
      height: 80,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}