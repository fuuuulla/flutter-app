import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static TextTheme get textTheme => GoogleFonts.dmSansTextTheme().copyWith(
    displayLarge: _playfair(32, FontWeight.w700),
    displayMedium: _playfair(28, FontWeight.w600),
    displaySmall: _playfair(24, FontWeight.w600),
    headlineLarge: _playfair(22, FontWeight.w600),
    headlineMedium: _playfair(20, FontWeight.w500),
    headlineSmall: _playfair(18, FontWeight.w500),
    titleLarge:  _dmSans(18, FontWeight.w600),
    titleMedium: _dmSans(16, FontWeight.w500),
    titleSmall:  _dmSans(14, FontWeight.w500),
    bodyLarge:   _dmSans(16, FontWeight.w400),
    bodyMedium:  _dmSans(14, FontWeight.w400),
    bodySmall:   _dmSans(12, FontWeight.w400),
    labelLarge:  _dmSans(14, FontWeight.w500),
    labelMedium: _dmSans(12, FontWeight.w500),
    labelSmall:  _dmSans(11, FontWeight.w500),
  );

  static TextStyle _playfair(double size, FontWeight weight) =>
      TextStyle(fontFamily: 'Playfair', fontSize: size, fontWeight: weight);

  static TextStyle _dmSans(double size, FontWeight weight) =>
      GoogleFonts.dmSans(fontSize: size, fontWeight: weight);

  // Convenience styles
  static TextStyle get appBarTitle => _playfair(20, FontWeight.w600)
      .copyWith(color: Colors.white);

  static TextStyle get chatMessage => _dmSans(14, FontWeight.w400)
      .copyWith(height: 1.45);

  static TextStyle get timestamp => _dmSans(11, FontWeight.w400)
      .copyWith(color: AppColors.brownLight);

  static TextStyle get unreadBadge => _dmSans(10, FontWeight.w600)
      .copyWith(color: Colors.white);
}