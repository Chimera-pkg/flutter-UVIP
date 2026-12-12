import 'package:flutter/material.dart';

/// Token warna halaman auth (login & register).
///
/// Nilai light/dark diambil dari sampling piksel mockup:
/// - light: kanvas #FBFCFF dengan blob #C4F1FC / #B7F0F9 / #BEF2FA
/// - dark : gradasi #06243B -> #021E34 -> #041320 dengan arc #01567B
@immutable
class AuthPalette {
  const AuthPalette({
    required this.dark,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.blobTopRight,
    required this.blobBottomLeft,
    required this.blobBottomRight,
    required this.title,
    required this.subtitle,
    required this.fieldFill,
    required this.fieldBorder,
    required this.fieldFocus,
    required this.fieldIcon,
    required this.fieldHint,
    required this.cta,
    required this.ctaLabel,
    required this.link,
    required this.error,
  });

  final bool dark;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color blobTopRight;
  final Color blobBottomLeft;
  final Color blobBottomRight;
  final Color title;
  final Color subtitle;
  final Color fieldFill;
  final Color fieldBorder;
  final Color fieldFocus;
  final Color fieldIcon;
  final Color fieldHint;
  final Color cta;
  final Color ctaLabel;
  final Color link;
  final Color error;

  static const AuthPalette light = AuthPalette(
    dark: false,
    bgTop: Color(0xFFFBFCFF),
    bgMid: Color(0xFFFBFCFF),
    bgBottom: Color(0xFFF7FBFE),
    blobTopRight: Color(0xFFC4F1FC),
    blobBottomLeft: Color(0xFFB7F0F9),
    blobBottomRight: Color(0xFFBEF2FA),
    title: Color(0xFF0B1B33),
    subtitle: Color(0xFF64748B),
    fieldFill: Color(0xFFFFFFFF),
    fieldBorder: Color(0xFFCBD5E1),
    fieldFocus: Color(0xFF01BBD6),
    fieldIcon: Color(0xFF334155),
    fieldHint: Color(0xFF64748B),
    cta: Color(0xFF01BBD6),
    ctaLabel: Color(0xFF03182C),
    link: Color(0xFF03182C),
    error: Color(0xFFDC2626),
  );

  static const AuthPalette darkNavy = AuthPalette(
    dark: true,
    bgTop: Color(0xFF06243B),
    bgMid: Color(0xFF021E34),
    bgBottom: Color(0xFF041320),
    blobTopRight: Color(0xFF0E3350),
    blobBottomLeft: Color(0xFF01567B),
    blobBottomRight: Color(0xFF013A57),
    title: Color(0xFFFFFFFF),
    subtitle: Color(0xFFB0C4D8),
    fieldFill: Color(0xB30A2540),
    fieldBorder: Color(0x38FFFFFF),
    fieldFocus: Color(0xFF01F5FE),
    fieldIcon: Color(0xFF8FA6BC),
    fieldHint: Color(0xFF8FA6BC),
    cta: Color(0xFF01F5FE),
    ctaLabel: Color(0xFF03182C),
    link: Color(0xFFE2EEF8),
    error: Color(0xFFFF8A80),
  );

  /// Mengikuti tema aplikasi (ThemeMode), bukan hanya brightness sistem,
  /// agar toggle dark mode di homepage berlaku juga di halaman auth.
  static AuthPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkNavy : light;
}
