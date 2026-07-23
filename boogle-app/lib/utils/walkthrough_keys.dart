// utils/walkthrough_keys.dart — Anclas de las burbujas del recorrido guiado.
//
// El que pinta el botón (HomeScreen, AppBottomBar) y el que dibuja la burbuja
// encima (MainScreen) son widgets distintos y hermanos, así que necesitan un
// punto de encuentro: una GlobalKey compartida.
//
// IMPORTANTE: estas claves son de INSTANCIA, no estáticas. Cada MainScreen crea
// su propio juego y lo reparte a sus hijos. Si fueran estáticas y llegara a
// existir un segundo árbol con los mismos widgets —p. ej. al recrearse la
// Activity de Android tras volver de una app externa (compartir un enlace),
// mientras el árbol viejo aún se desmonta— ambos usarían la MISMA GlobalKey a la
// vez y Flutter lanzaría "Multiple widgets used the same GlobalKey", tirando el
// subárbol de los botones (desaparecían los 4 modos del Home hasta reiniciar).
import 'package:flutter/widgets.dart';

class WalkthroughKeys {
  WalkthroughKeys();

  final GlobalKey singlePlayer = GlobalKey(debugLabel: 'wt_single_player');
  final GlobalKey dailyChallenge = GlobalKey(debugLabel: 'wt_daily');
  final GlobalKey botMatch = GlobalKey(debugLabel: 'wt_bot');
  final GlobalKey multiplayer = GlobalKey(debugLabel: 'wt_multiplayer');
  final GlobalKey achievementsTab = GlobalKey(debugLabel: 'wt_achievements');
  final GlobalKey profileTab = GlobalKey(debugLabel: 'wt_profile');
}
