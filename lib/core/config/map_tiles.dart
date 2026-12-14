/// Sumber tile peta.
///
/// Sengaja memakai penyedia yang **sama untuk mode terang dan gelap** supaya
/// perilaku peta konsisten. Default tanpa API key: OpenStreetMap (jalan) dan
/// Esri World Imagery (satelit). Jika ingin MapTiler, jalankan app dengan:
///
/// `flutter run --dart-define=MAPTILER_KEY=<api-key>`
class MapTiles {
  const MapTiles._();

  static const String mapTilerKey = String.fromEnvironment('MAPTILER_KEY');

  static const String osm = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String esriSatellite =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

  static bool get hasApiKey => mapTilerKey.isNotEmpty;

  static String url({required bool satellite}) {
    if (satellite) {
      if (hasApiKey) {
        return 'https://api.maptiler.com/tiles/satellite-v2/{z}/{x}/{y}.jpg?key=$mapTilerKey';
      }
      return esriSatellite;
    }

    if (hasApiKey) {
      return 'https://api.maptiler.com/maps/streets-v2/256/{z}/{x}/{y}.png?key=$mapTilerKey';
    }
    return osm;
  }

  static String attribution({required bool satellite}) {
    if (satellite) {
      return hasApiKey
          ? '© MapTiler · © Esri'
          : 'Imagery © Esri, Maxar, Earthstar Geographics';
    }
    return hasApiKey
        ? '© MapTiler · © OpenStreetMap contributors'
        : '© OpenStreetMap contributors';
  }
}
