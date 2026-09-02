import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography tokens chuẩn Manrope theo DESIGN.md
class AppTypography {
  AppTypography._();

  static const String fontFamily = 'Manrope';

  static TextStyle get h1 => GoogleFonts.manrope(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF1E293B),
    letterSpacing: -0.5,
  );

  static TextStyle get h2 => GoogleFonts.manrope(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF1E293B),
    letterSpacing: -0.3,
  );

  static TextStyle get h3 => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF1E293B),
  );

  static TextStyle get body => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF1E293B),
  );

  static TextStyle get bodyBold => GoogleFonts.manrope(
    fontSize: 14,
    fontWeight: FontWeight.bold,
    color: const Color(0xFF1E293B),
  );

  static TextStyle get caption => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: const Color(0xFF64748B),
  );

  static TextStyle get label => GoogleFonts.manrope(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: const Color(0xFF64748B),
    letterSpacing: 0.2,
  );

  static TextStyle get button => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
}
