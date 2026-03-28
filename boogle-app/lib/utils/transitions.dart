// lib/utils/transitions.dart
import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';

class AppTransitions {
  static const _duration = Duration(milliseconds: 300);
  
  static Route fade(Widget page) {
    return PageTransition(
      type: PageTransitionType.fade,
      duration: _duration,
      child: page,
    );
  }
  
  static Route slide(Widget page) {
    return PageTransition(
      type: PageTransitionType.rightToLeft,
      duration: _duration,
      child: page,
    );
  }
  
  static Route scale(Widget page) {
    return PageTransition(
      type: PageTransitionType.scale,
      alignment: Alignment.center,
      duration: _duration,
      child: page,
    );
  }
}