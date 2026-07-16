// utils/walkthrough_keys.dart — Anclas de las burbujas del recorrido guiado.
//
// Claves GLOBALES y estáticas: el que pinta el botón (HomeScreen, AppBottomBar)
// y el que dibuja la burbuja encima (MainScreen) son widgets distintos y
// hermanos, así que necesitan un punto de encuentro. Solo hay una instancia viva
// de cada uno de estos botones, que es lo que hace legítimo el atajo.
import 'package:flutter/widgets.dart';

class WalkthroughKeys {
  static final GlobalKey singlePlayer = GlobalKey(debugLabel: 'wt_single_player');
  static final GlobalKey dailyChallenge = GlobalKey(debugLabel: 'wt_daily');
  static final GlobalKey botMatch = GlobalKey(debugLabel: 'wt_bot');
  static final GlobalKey multiplayer = GlobalKey(debugLabel: 'wt_multiplayer');
  static final GlobalKey achievementsTab = GlobalKey(debugLabel: 'wt_achievements');
  static final GlobalKey profileTab = GlobalKey(debugLabel: 'wt_profile');
}
