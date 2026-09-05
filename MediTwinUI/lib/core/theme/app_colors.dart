import 'package:flutter/material.dart';

class AppColors {
  // ── Primary & Accents ──────────────────────────────────────────────────────
  /// Main blue — slightly warmer hue, confident without being harsh
  static const Color primary = Color(0xFF4F7FEF);

  /// Text on primary surfaces
  static const Color onPrimary = Color(0xFFFFFFFF);

  /// Light secondary / tints
  static const Color secondary = Color(0xFF93B8FF);
  static const Color accent = Color(0xFFEBF1FF);

  // ── Background & Surfaces ──────────────────────────────────────────────────
  /// Page canvas — very slightly warm, not pure white, so cards pop
  static const Color background = Color(0xFFF3F5FA); // was 0xFFF8FAFC

  /// Card / container surfaces — pure white for clear separation
  static const Color surface = Color(0xFFFFFFFF);

  /// Elevated surface (dialogs, sheets) — a hair off-white
  static const Color surfaceElevated = Color(0xFFFBFCFE);

  // ── Shadows ────────────────────────────────────────────────────────────────
  /// Resting shadow: barely visible, just enough to lift a card
  static const Color shadowSoft = Color(0x0A1E3A5F); // ~4% dark-blue tint

  /// Hover / active shadow: slightly stronger, same hue family
  static const Color shadowMedium = Color(0x161E3A5F); // ~9% dark-blue tint

  // ── State Colors ───────────────────────────────────────────────────────────
  /// Error — softened coral, not aggressive
  static const Color error = Color(0xFFE85C5C);

  /// Success — fresh, slightly desaturated green
  static const Color success = Color(0xFF4CAF7D);

  /// Warning — muted amber
  static const Color warning = Color(0xFFF5A623);

  /// Offline / neutral
  static const Color offlineIndicator = Color(0xFF94A3B8);

  // ── Text ───────────────────────────────────────────────────────────────────
  /// Headings / strong text — deep slate (not full black = softer)
  static const Color textPrimary = Color(0xFF18243E); // was 0xFF1E293B

  /// Body / descriptive text
  static const Color textBody = Color(0xFF374151);

  /// Labels / captions / secondary info
  static const Color textSecondary = Color(0xFF6B7A99); // was 0xFF64748B

  /// Disabled / placeholder text
  static const Color textDisabled = Color(0xFFB0BAD0);

  // ── Borders ────────────────────────────────────────────────────────────────
  /// Default border — featherlight, almost invisible
  static const Color border = Color(0xFFE4E9F2); // was 0xFFE2E8F0

  /// Subtle border on interactive hover
  static const Color borderHover = Color(0xFFCBD5E8);

  /// Focused / selected border (same hue as primary, lighter)
  static const Color borderFocus = Color(0xFF4F7FEF);

  // ── Convenience helpers ────────────────────────────────────────────────────
  /// Preset card box-shadow list — resting state
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: shadowSoft,
      blurRadius: 14,
      spreadRadius: 0,
      offset: const Offset(0, 3),
    ),
  ];

  /// Preset card box-shadow list — hover / elevated state
  static List<BoxShadow> get cardShadowHover => [
    BoxShadow(
      color: shadowMedium,
      blurRadius: 24,
      spreadRadius: 0,
      offset: const Offset(0, 6),
    ),
  ];
}
