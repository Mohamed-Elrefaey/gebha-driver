/// Where the map pictures come from: TomTom, as in the customer app.
class MapTiles {
  /// Double density for the same area, with Arabic names where TomTom has them.
  const MapTiles.tomTom(String key)
    : lightUrl = '$_tomTom/main/{z}/{x}/{y}.png?key=$key$_options',
      darkUrl = '$_tomTom/night/{z}/{x}/{y}.png?key=$key$_options';

  static const String _tomTom = 'https://api.tomtom.com/map/1/tile/basic';
  static const String _options = '&tileSize=512&language=ar';

  /// The key comes from `--dart-define=TOMTOM_MAPS_KEY=...`. Null without one,
  /// which means no map.
  static MapTiles? forBuild({
    String key = const String.fromEnvironment('TOMTOM_MAPS_KEY'),
  }) => key.isEmpty ? null : MapTiles.tomTom(key);

  final String lightUrl;
  final String darkUrl;

  /// Always visible on the map.
  String get attribution => '© TomTom, © OpenStreetMap';
}
