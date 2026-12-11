import 'package:flutter/material.dart';

/// Logo brand UrbanLens AI.
///
/// Aset `app_logo.png` dipakai untuk latar terang, `app_logo_dark.png`
/// (teks putih) untuk latar gelap.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width = 220, this.dark = false});

  static const String lightAsset = 'assets/icon/app_logo.png';
  static const String darkAsset = 'assets/icon/app_logo_dark.png';

  final double width;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'UrbanLens AI',
      child: Image.asset(
        dark ? darkAsset : lightAsset,
        width: width,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
