// widgets/mascot_widget.dart - VERSIÓN CON TODOS LOS LETRIS
import 'package:flutter/material.dart';

/// Enumeración de todos los estados/moods de LETRI
enum MascotMood {
  // === EMOCIONES BÁSICAS ===
  happy,      // LETRI_HAPPY.webp - Feliz general
  sad,        // LETRI_SAD.webp - Triste
  angry,      // LETRI_ANGRY.webp - Enojado
  good,       // LETRI_GOOD.webp - Bien/neutral
  
  // === EMOCIONES ESPECÍFICAS ===
  excited,    // LETRI_EXCITED.webp - Emocionado
  confused,   // LETRI_CONFUSED.webp - Confundido
  sleepy,     // LETRI_SLEEPY.webp - Somnoliento
  thinking,   // LETRI_THINKING.webp - Pensando
  
  // === CELEBRACIONES ===
  champion,   // LETRI_CHAMPION.webp - Campeón
  party,      // LETRI_PARTY.webp - Fiesta
  birthday,   // LETRI_BIRTHDAY.webp - Cumpleaños
  fire,       // LETRI_FIRE.webp - En llamas (racha)
  rockstar,   // LETRI_ROCKSTAR.webp - Estrella de rock
  superhero,  // LETRI_SUPERHERO.webp - Superhéroe
  
  // === PROFESIONES ===
  artist,     // LETRI_ARTIST.webp - Artista
  builder,    // LETRI_BUILDER.webp - Constructor
  chef,       // LETRI_CHEF.webp - Chef
  detective,  // LETRI_DETECTIVE.webp - Detective
  music,      // LETRI_MUSIC.webp - Músico
  pirate,     // LETRI_PIRATE.webp - Pirata
  scientist,  // LETRI_SCIENTIST.webp - Científico
  sports,     // LETRI_SPORTS.webp - Deportista
  teacher,    // LETRI_TEACHER.webp - Profesor
  wizard,     // LETRI_WIZARD.webp - Mago
  astronaut,  // LETRI_ASTRONAUT.webp - Astronauta
  ninja,      // LETRI_NINJA.webp - Ninja
  
  // === PAÍSES ===
  spain,      // LETRI_SPAIN.webp - España
  usa,        // LETRI_USA.webp - USA
  uk,         // LETRI_UK.webp - UK
  france,     // LETRI_FRANCE.webp - Francia
  germany,    // LETRI_GERMANY.webp - Alemania
  brazil,     // LETRI_BRAZIL.webp - Brasil
  portugal,   // LETRI_PORTUGAL.webp - Portugal
  italy,        // LETRI_ITALIA.webp - Italia
  netherlands,  // LETRI_PAISESBAJOS.webp - Países Bajos
  indonesia,    // LETRI_INDONESIA.webp - Indonesia
  turkey,       // LETRI_TURQUIA.webp - Turquía
  poland,       // LETRI_POLONIA.webp - Polonia

  // === ESTACIONES/FECHAS ===
  spring,     // LETRI_SPRING.webp - Primavera
  summer,     // LETRI_SUMMER.webp - Verano
  autumn,     // LETRI_AUTUMN.webp - Otoño
  winter,     // LETRI_WINTER.webp - Invierno
  christmas,  // LETRI_CHRISTMAS.webp - Navidad
  halloween,  // LETRI_HALLOWEEN.webp - Halloween
  newyear,    // LETRI_NEWYEAR.webp - Año nuevo
  valentine,  // LETRI_VALENTINE.webp - San Valentín
  
  // === ESPECIALES ===
  ice,        // LETRI_ICE.webp - Hielo/frío
  rainbow,    // LETRI_RAINBOW.webp - Arcoíris
}

/// Widget de mascota con imagen
class MascotWidget extends StatelessWidget {
  final MascotMood mood;
  final double size;

  const MascotWidget({
    super.key,
    required this.mood,
    this.size = 100,
  });

  /// Obtener ruta de imagen según el mood
  String _getImagePath(MascotMood mood) {
    switch (mood) {
      // Emociones básicas
      case MascotMood.happy:
        return 'assets/images/letri/LETRI_HAPPY.webp';
      case MascotMood.sad:
        return 'assets/images/letri/LETRI_SAD.webp';
      case MascotMood.angry:
        return 'assets/images/letri/LETRI_ANGRY.webp';
      case MascotMood.good:
        return 'assets/images/letri/LETRI_GOOD.webp';
      
      // Emociones específicas
      case MascotMood.excited:
        return 'assets/images/letri/LETRI_EXCITED.webp';
      case MascotMood.confused:
        return 'assets/images/letri/LETRI_CONFUSED.webp';
      case MascotMood.sleepy:
        return 'assets/images/letri/LETRI_SLEEPY.webp';
      case MascotMood.thinking:
        return 'assets/images/letri/LETRI_THINKING.webp';
      
      // Celebraciones
      case MascotMood.champion:
        return 'assets/images/letri/LETRI_CHAMPION.webp';
      case MascotMood.party:
        return 'assets/images/letri/LETRI_PARTY.webp';
      case MascotMood.birthday:
        return 'assets/images/letri/LETRI_BIRTHDAY.webp';
      case MascotMood.fire:
        return 'assets/images/letri/LETRI_FIRE.webp';
      case MascotMood.rockstar:
        return 'assets/images/letri/LETRI_ROCKSTAR.webp';
      case MascotMood.superhero:
        return 'assets/images/letri/LETRI_SUPERHERO.webp';
      
      // Profesiones
      case MascotMood.artist:
        return 'assets/images/letri/LETRI_ARTIST.webp';
      case MascotMood.builder:
        return 'assets/images/letri/LETRI_BUILDER.webp';
      case MascotMood.chef:
        return 'assets/images/letri/LETRI_CHEF.webp';
      case MascotMood.detective:
        return 'assets/images/letri/LETRI_DETECTIVE.webp';
      case MascotMood.music:
        return 'assets/images/letri/LETRI_MUSIC.webp';
      case MascotMood.pirate:
        return 'assets/images/letri/LETRI_PIRATE.webp';
      case MascotMood.scientist:
        return 'assets/images/letri/LETRI_SCIENTIST.webp';
      case MascotMood.sports:
        return 'assets/images/letri/LETRI_SPORTS.webp';
      case MascotMood.teacher:
        return 'assets/images/letri/LETRI_TEACHER.webp';
      case MascotMood.wizard:
        return 'assets/images/letri/LETRI_WIZARD.webp';
      case MascotMood.astronaut:
        return 'assets/images/letri/LETRI_ASTRONAUT.webp';
      case MascotMood.ninja:
        return 'assets/images/letri/LETRI_NINJA.webp';
      
      // Países
      case MascotMood.spain:
        return 'assets/images/letri/LETRI_SPAIN.webp';
      case MascotMood.usa:
        return 'assets/images/letri/LETRI_USA.webp';
      case MascotMood.uk:
        return 'assets/images/letri/LETRI_UK.webp';
      case MascotMood.france:
        return 'assets/images/letri/LETRI_FRANCE.webp';
      case MascotMood.germany:
        return 'assets/images/letri/LETRI_GERMANY.webp';
      case MascotMood.brazil:
        return 'assets/images/letri/LETRI_BRAZIL.webp';
      case MascotMood.portugal:
        return 'assets/images/letri/LETRI_PORTUGAL.webp';
      case MascotMood.italy:
        return 'assets/images/letri/LETRI_ITALIA.webp';
      case MascotMood.netherlands:
        return 'assets/images/letri/LETRI_PAISESBAJOS.webp';
      case MascotMood.indonesia:
        return 'assets/images/letri/LETRI_INDONESIA.webp';
      case MascotMood.turkey:
        return 'assets/images/letri/LETRI_TURQUIA.webp';
      case MascotMood.poland:
        return 'assets/images/letri/LETRI_POLONIA.webp';
      
      // Estaciones/fechas
      case MascotMood.spring:
        return 'assets/images/letri/LETRI_SPRING.webp';
      case MascotMood.summer:
        return 'assets/images/letri/LETRI_SUMMER.webp';
      case MascotMood.autumn:
        return 'assets/images/letri/LETRI_AUTUMN.webp';
      case MascotMood.winter:
        return 'assets/images/letri/LETRI_WINTER.webp';
      case MascotMood.christmas:
        return 'assets/images/letri/LETRI_CHRISTMAS.webp';
      case MascotMood.halloween:
        return 'assets/images/letri/LETRI_HALLOWEEN.webp';
      case MascotMood.newyear:
        return 'assets/images/letri/LETRI_NEWYEAR.webp';
      case MascotMood.valentine:
        return 'assets/images/letri/LETRI_VALENTINE.webp';
      
      // Especiales
      case MascotMood.ice:
        return 'assets/images/letri/LETRI_ICE.webp';
      case MascotMood.rainbow:
        return 'assets/images/letri/LETRI_RAINBOW.webp';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _getImagePath(mood),
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      cacheWidth: (size * 2).toInt(),
      cacheHeight: (size * 2).toInt(),
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.emoji_emotions,
          size: size,
          color: Colors.grey,
        );
      },
    );
  }
}

/// Widget de mascota animada con rebote
class AnimatedMascot extends StatefulWidget {
  final MascotMood mood;
  final String phrase;
  final double size;

  const AnimatedMascot({
    super.key,
    required this.mood,
    required this.phrase,
    this.size = 120,
  });

  @override
  State<AnimatedMascot> createState() => _AnimatedMascotState();
}

class _AnimatedMascotState extends State<AnimatedMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.1, end: 0.95)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.95, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_controller);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScaleTransition(
          scale: _scaleAnimation,
          child: MascotWidget(
            mood: widget.mood,
            size: widget.size,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue.shade200, width: 2),
          ),
          child: Text(
            widget.phrase,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade800,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// Widget compacto para avatar
class MascotAvatar extends StatelessWidget {
  final MascotMood mood;
  final double size;

  const MascotAvatar({
    super.key,
    required this.mood,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return MascotWidget(
      mood: mood,
      size: size,
    );
  }
}