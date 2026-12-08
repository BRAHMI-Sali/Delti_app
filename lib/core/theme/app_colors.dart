import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // to prevent initiating ths class

  static const Color primaryColor = Color(
    0xFFFBBF24,
  ); // Golden yellow : you know which one i'm talking about
  static const Color secondaryColor = Color.fromARGB(
    255,
    8,
    6,
    75,
  ); //blue-nuit li 5demt bih some icons
  static const Color scaffoldBackground = Color(
    0xFFFFF8EE,
  ); //creamy color , for the main bachground of the app
  static const Color surfaceColor = Colors.white; //used inside cards and within main areas like ticket card , and the buttom navigation bar
  static const Color textPrimaryColor = Color(
    0xFF1E293B,
  ); //le texte blue nuit des  titres
  static const Color textScondaryColor = Color(
    0xFF64748B,
  ); //te3 subtitles and placeholders
  static const Color statusColor = Color(
    0xFF16A34A,
  ); // t3 online queue and the openiing time of the service office
  // static const Color decorativeColor1 = Color(0xFFF6E7BE);// la couleur li rahi f circles t3 decoration
  // static const Color decorativeColor2 = Color(0xFFFAEFD2);

  static const decorativeColor1 = Color.fromARGB(
    255,
    255,
    214,
    111,
  ); // deeper sand-gold
  static const decorativeColor2 = Color(0xFFFFF1CC); // lighter
  static const Color containerTintColor = Color(0xFFF3EFE6); //this one for the circle around the category icon - check the design to know what iam talking about
  static const Color errorColor = Color(0xFFEF4444);

  // Short aliases used by the merged MVP widgets.
  static const Color navy = secondaryColor;
  static const Color yellow = primaryColor;
  static const Color softYellow = decorativeColor2;
  static const Color paleYellow = decorativeColor1;
  static const Color muted = textScondaryColor;
  static const Color card = surfaceColor;
  static const Color cream = scaffoldBackground;
  static const Color green = statusColor;
}
