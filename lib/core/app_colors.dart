import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary — Burgundy
  static const Color burgundy       = Color(0xFF6B1A2A);
  static const Color burgundyDark   = Color(0xFF4A1020);
  static const Color burgundyLight  = Color(0xFF8B2339);
  static const Color burgundyFaint  = Color(0xFFF9F0F2);

  // Secondary — Brown
  static const Color brown          = Color(0xFF8B6347);
  static const Color brownLight     = Color(0xFFC49A6C);
  static const Color brownFaint     = Color(0xFFF5EDE0);

  // Accent — Gold
  static const Color gold           = Color(0xFFC8A96A);
  static const Color goldLight      = Color(0xFFE8D5A8);

  // Surfaces
  static const Color cream          = Color(0xFFF5EDE0);
  static const Color creamDark      = Color(0xFFEDD9C0);
  static const Color white          = Color(0xFFFFFFFF);
  static const Color darkSurface    = Color(0xFF1A0A10);
  static const Color darkSurface2   = Color(0xFF2A1018);

  // Semantic
  static const Color success        = Color(0xFF2E7D52);
  static const Color error          = Color(0xFFB71C1C);
  static const Color warning        = Color(0xFFF57F17);

  // Message bubbles
  static const Color sentBubble     = burgundy;
  static const Color receivedBubble = white;

  // Gradients
  static LinearGradient get headerGradient => const LinearGradient(
    colors: [burgundyDark, burgundy, brown],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient get splashGradient => const LinearGradient(
    colors: [burgundyDark, Color(0xFF7A2030), brown],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}