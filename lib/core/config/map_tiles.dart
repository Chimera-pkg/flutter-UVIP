import 'package:flutter/material.dart';

/// Sumber tile peta.
///
/// Default memakai penyedia tanpa API key (CARTO / Esri). Jika ingin memakai
/// MapTiler (lebih stabil untuk produksi), jalankan app dengan:
///
/// `flutter run --dart-define=MAPTILER_KEY=<api-key>`
class MapTiles {
  const MapTiles._();

  static const String mapTilerKey = String.fromEnvironment('MAPTILER_KEY');

  static const String osm = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String cartoLight =
      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';
  static const String cartoDark =
      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png';
  static const String esriSatellite =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  static const List<String> subdomains = ['a', 'b', 'c', 'd'];

  static bool get hasApiKey => mapTilerKey.isNotEmpty;

  static String url({
    required bool satellite,
    required Brightness brightness,
  }) {
    if (satellite) {
      if (hasApiKey) {
        return 'https://api.maptiler.com/tiles/satellite-v2/{z}/{x}/{y}.jpg?key=$mapTilerKey';
      }
      return esriSatellite;
    }

    if (hasApiKey) {
      final style =
          brightness == Brightness.dark ? 'dataviz-dark' : 'streets-v2';
      return 'https://api.maptiler.com/maps/$style/256/{z}/{x}/{y}.png?key=$mapTilerKey';
    }

    return brightness == Brightness.dark ? cartoDark : cartoLight;
  }

  static String attribution({required bool satellite}) {
    if (satellite) {
      return hasApiKey
          ? '© MapTiler · © Esri'
          : 'Imagery © Esri, Maxar, Earthstar Geographics';
    }
    return '© OpenStreetMap contributors · © CARTO';
  }
}
