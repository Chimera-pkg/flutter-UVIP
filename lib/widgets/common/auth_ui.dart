import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uvip/core/theme/auth_palette.dart';

/// Latar halaman auth: hero foto Kayutangan dengan gradasi halus ke kanvas
/// light/dark serta aksen "blob" radial di bagian bawah.
class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    required this.palette,
    required this.child,
    this.showHero = true,
  });

  static const String heroAsset = 'assets/auth_hero.jpg';

  final AuthPalette palette;
  final Widget child;
  final bool showHero;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final heroHeight = (screenHeight * 0.42).clamp(240.0, 380.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            palette.dark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: palette.bgBottom,
        systemNavigationBarIconBrightness:
            palette.dark ? Brightness.light : Brightness.dark,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [palette.bgTop, palette.bgMid, palette.bgBottom],
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (showHero)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: heroHeight,
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _HeroPhoto(dark: palette.dark),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: palette.dark
                                ? [
                                    const Color(0x6603182C),
                                    const Color(0x33041E36),
                                    palette.bgTop.withValues(alpha: 0.78),
                                    palette.bgTop,
                                  ]
                                : [
                                    const Color(0x33FFFFFF),
                                    const Color(0x1AFFFFFF),
                                    palette.bgTop.withValues(alpha: 0.78),
                                    palette.bgTop,
                                  ],
                            stops: const [0.0, 0.32, 0.74, 1.0],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (!showHero)
              _Glow(
                center: const Alignment(0.95, -1.05),
                radius: 0.85,
                color: palette.blobTopRight,
                opacity: 1,
              ),
            _Glow(
              center: const Alignment(-1.0, 1.05),
              radius: 0.95,
              color: palette.blobBottomLeft,
              opacity: palette.dark ? 0.9 : 0.85,
            ),
            _Glow(
              center: const Alignment(1.05, 1.0),
              radius: 0.85,
              color: palette.blobBottomRight,
              opacity: palette.dark ? 0.7 : 0.8,
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _HeroPhoto extends StatelessWidget {
  const _HeroPhoto({required this.dark});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      AuthBackground.heroAsset,
      fit: BoxFit.cover,
      alignment: const Alignment(0.0, -0.35),
      filterQuality: FilterQuality.medium,
    );

    if (!dark) return image;

    return ColorFiltered(
      colorFilter: ColorFilter.mode(
        const Color(0xFF03182C).withValues(alpha: 0.50),
        BlendMode.darken,
      ),
      child: image,
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({
    required this.center,
    required this.radius,
    required this.color,
    required this.opacity,
  });

  final Alignment center;
  final double radius;
  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: center,
            radius: radius,
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * 0.55),
              color.withValues(alpha: 0),
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Dekorasi input yang sama untuk login & register.
InputDecoration authInputDecoration(
  AuthPalette palette, {
  required String hint,
  required IconData icon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: palette.fieldHint, fontSize: 15),
    prefixIcon: Icon(icon, color: palette.fieldIcon, size: 22),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: palette.fieldFill,
    contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    enabledBorder: border(palette.fieldBorder),
    border: border(palette.fieldBorder),
    focusedBorder: border(palette.fieldFocus, 1.5),
    errorBorder: border(palette.error),
    focusedErrorBorder: border(palette.error, 1.5),
    errorStyle: TextStyle(color: palette.error, fontSize: 12),
  );
}

/// Tombol utama auth (Login / Register).
ButtonStyle authPrimaryButtonStyle(AuthPalette palette) =>
    ElevatedButton.styleFrom(
      backgroundColor: palette.cta,
      foregroundColor: palette.ctaLabel,
      disabledBackgroundColor: palette.cta.withValues(alpha: 0.6),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
