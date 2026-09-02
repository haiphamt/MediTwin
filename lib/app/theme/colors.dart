import 'package:flutter/material.dart';

/// Bảng màu chính của MediTwin - dùng chung cho Mobile + Web
class AppColors {
  AppColors._();

  // Primary - Xanh dương y tế (Medical Blue)
  static const Color primary = Color(0xFF0058BC);
  static const Color primaryLight = Color(0xFF2679E2);
  static const Color primaryDark = Color(0xFF00418F);

  // Secondary & Tertiary
  static const Color secondary = Colors.white;
  static const Color tertiary = Color(0xFF006574);
  static const Color accent = Color(0xFF00C4DF);
  static const Color accentLight = Color(0xFFE0F7FA);

  // Background
  static const Color scaffoldBg = Color(0xFFF8FAFC);
  static const Color cardBg = Colors.white;
  static const Color surfaceBg = Color(0xFFEFF4FF);

  // Text
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);

  // Warning Badge Colors (MAJOR/MODERATE/MINOR)
  static const Color majorRed = Color(0xFFE74C3C);
  static const Color moderateYellow = Color(0xFFF39C12);
  static const Color minorGrey = Color(0xFF95A5A6);

  // Status (Verified, Pending, Rejected)
  static const Color verifiedGreen = Color(0xFF27AE60);
  static const Color pendingOrange = Color(0xFFF39C12);
  static const Color rejectedRed = Color(0xFFE74C3C);

  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // Neutral
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFF1F5F9);
  static const Color disabled = Color(0xFFCBD5E1);
}

