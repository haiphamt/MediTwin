import 'package:flutter/material.dart';

/// ─────────────────────────────────────────────────────────────────────
///  MediTwin Admin — "Slate Medical" Design System v3.0
///  Triết lý: Canvas xám đá sâu + Sapphire accent + Surface trắng tinh
///  Tránh: pastel đơn điệu, gradient tím/neon, border-radius = 0
/// ─────────────────────────────────────────────────────────────────────
class AppColors {
  // ── Brand / Primary (Sapphire Medical Blue) ──────────────────────────
  static const Color primary       = Color(0xFF2563EB); // Sapphire-600
  static const Color primaryDark   = Color(0xFF1D4ED8); // Sapphire-700
  static const Color primaryLight  = Color(0xFF3B82F6); // Sapphire-500
  static const Color onPrimary     = Color(0xFFFFFFFF);
  static const Color primaryContainer      = Color(0xFFDBEAFE); // Blue-100
  static const Color onPrimaryContainer   = Color(0xFF1E3A8A); // Blue-900
  static const Color primaryMuted  = Color(0xFFEFF6FF); // Blue-50 (label chips)

  // ── Secondary (Cool Slate) ────────────────────────────────────────────
  static const Color secondary     = Color(0xFF64748B); // Slate-500
  static const Color onSecondary   = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFF1F5F9); // Slate-100

  // ── Canvas / Backgrounds ─────────────────────────────────────────────
  // Page background (slightly off-white, clean)
  static const Color background    = Color(0xFFF8FAFC); // Slate-50
  static const Color onBackground  = Color(0xFF0F172A); // Slate-950

  // Sidebar & shell background (deep slate)
  static const Color sidebarBg    = Color(0xFF0F172A); // Slate-950
  static const Color sidebarSurface = Color(0xFF1E293B); // Slate-800 (hover/active bg)
  static const Color sidebarBorder  = Color(0xFF334155); // Slate-700

  // ── Surface (cards, panels) ───────────────────────────────────────────
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color onSurface     = Color(0xFF0F172A); // Slate-950
  static const Color onSurfaceVariant = Color(0xFF475569); // Slate-600

  static const Color surfaceContainer      = Color(0xFFF1F5F9); // Slate-100
  static const Color surfaceContainerLow   = Color(0xFFF8FAFC); // Slate-50
  static const Color surfaceContainerHigh  = Color(0xFFE2E8F0); // Slate-200
  static const Color surfaceContainerHighest = Color(0xFFCBD5E1); // Slate-300
  static const Color surfaceContainerLowest  = Color(0xFFFFFFFF);

  // ── Borders & Outlines ───────────────────────────────────────────────
  static const Color outline        = Color(0xFF94A3B8); // Slate-400
  static const Color outlineVariant = Color(0xFFE2E8F0); // Slate-200
  static const Color cardBorder     = Color(0xFFE2E8F0);
  static const Color hoverHighlight = Color(0xFFF1F5F9);

  // ── Accent (Teal / Cyan — for charts & highlights) ───────────────────
  static const Color accentTeal = Color(0xFF0891B2); // Cyan-600
  static const Color accentMint = Color(0xFF059669); // Emerald-600
  static const Color accentCyan = Color(0xFF06B6D4); // Cyan-500

  // ── Status Colors (Semantic — 3-level alert system) ──────────────────
  // MAJOR — đỏ
  static const Color error            = Color(0xFFDC2626); // Red-600
  static const Color onError          = Color(0xFFFFFFFF);
  static const Color errorContainer   = Color(0xFFFEF2F2); // Red-50
  static const Color onErrorContainer = Color(0xFF991B1B); // Red-800

  // MODERATE — vàng
  static const Color warning          = Color(0xFFD97706); // Amber-600
  static const Color warningContainer = Color(0xFFFFFBEB); // Amber-50

  // MINOR — xám
  static const Color info             = Color(0xFF0284C7); // Sky-600
  static const Color infoContainer    = Color(0xFFF0F9FF); // Sky-50

  // Semantic success
  static const Color success          = Color(0xFF16A34A); // Green-600
  static const Color successContainer = Color(0xFFF0FDF4); // Green-50

  // ── Status Badge Tokens (Soft tones — table, chip) ───────────────────
  // Verified / Active
  static const Color badgeVerifiedBg     = Color(0xFFD1FAE5); // Emerald-100
  static const Color badgeVerifiedText   = Color(0xFF065F46); // Emerald-800
  static const Color badgeVerifiedBorder = Color(0xFF6EE7B7); // Emerald-300

  // Pending / Warning
  static const Color badgePendingBg     = Color(0xFFFEF3C7); // Amber-100
  static const Color badgePendingText   = Color(0xFF92400E); // Amber-800
  static const Color badgePendingBorder = Color(0xFFFCD34D); // Amber-300

  // Rejected / Locked
  static const Color badgeRejectedBg     = Color(0xFFFEE2E2); // Red-100
  static const Color badgeRejectedText   = Color(0xFF991B1B); // Red-800
  static const Color badgeRejectedBorder = Color(0xFFFCA5A5); // Red-300

  // Info / Role Badge (blue)
  static const Color badgeInfoBg     = Color(0xFFDBEAFE); // Blue-100
  static const Color badgeInfoText   = Color(0xFF1E40AF); // Blue-800
  static const Color badgeInfoBorder = Color(0xFF93C5FD); // Blue-300

  // ── Dark Card (contrast section in dashboard) ─────────────────────────
  static const Color darkCardBackground = Color(0xFF0F172A); // Slate-950
  static const Color darkCardSurface    = Color(0xFF1E293B); // Slate-800

  // ── Legacy Pastel Aliases (dùng lại cho backward-compat) ────────────
  // Renamed to badge tokens — kept for widgets using old naming
  static const Color pastelBlueBg     = Color(0xFFDBEAFE);
  static const Color pastelBlueText   = Color(0xFF1E40AF);
  static const Color pastelBlueBorder = Color(0xFF93C5FD);

  static const Color pastelGreenBg     = Color(0xFFD1FAE5);
  static const Color pastelGreenText   = Color(0xFF065F46);
  static const Color pastelGreenBorder = Color(0xFF6EE7B7);

  static const Color pastelAmberBg     = Color(0xFFFEF3C7);
  static const Color pastelAmberText   = Color(0xFF92400E);
  static const Color pastelAmberBorder = Color(0xFFFCD34D);

  static const Color pastelRoseBg     = Color(0xFFFEE2E2);
  static const Color pastelRoseText   = Color(0xFF991B1B);
  static const Color pastelRoseBorder = Color(0xFFFCA5A5);

  static const Color pastelTealBg     = Color(0xFFCCFBF1);
  static const Color pastelTealText   = Color(0xFF134E4A);
  static const Color pastelTealBorder = Color(0xFF5EEAD4);

  static const Color pastelPurpleBg     = Color(0xFFEDE9FE);
  static const Color pastelPurpleText   = Color(0xFF4C1D95);
  static const Color pastelPurpleBorder = Color(0xFFC4B5FD);
}
