import 'package:flutter/material.dart';

class AppColors {
  // Primary & Accents (Pastel/Modern Theme)
  static const Color primary = Color(
    0xFF5B8DEF,
  ); // Vibrant modern blue for better contrast
  static const Color onPrimary = Color(
    0xFFFFFFFF,
  ); // Pure white text on primary
  static const Color secondary = Color(0xFF99C2FF); // The requested pastel blue
  static const Color accent = Color(0xFFE6F0FF); // Very light blue

  // Background & Surfaces
  static const Color background = Color(
    0xFFF8FAFC,
  ); // Slate 50 (Slight cool tint)
  static const Color surface = Color(0xFFFFFFFF); // Pure white for cards

  // State Colors
  static const Color error = Color(0xFFEE5E5E); // More vibrant coral red
  static const Color success = Color(0xFF66BB6A); // Fresh vibrant green
  static const Color warning = Color(0xFFFFB74D); // Soft orange
  static const Color offlineIndicator = Color(0xFF94A3B8); // Slate 400

  // Text Colors
  static const Color textPrimary = Color(0xFF1E293B); // Slate 800
  static const Color textSecondary = Color(0xFF64748B); // Slate 500

  // Borders
  static const Color border = Color(0xFFE2E8F0); // Slate 200
}
