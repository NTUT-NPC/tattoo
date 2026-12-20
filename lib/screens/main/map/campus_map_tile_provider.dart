import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart';

/// Loads visible OSM tiles with a bounded cache and a viewport-scoped client.
/// Failed tiles stay transparent so cached campus outlines remain usable.
class CampusMapTileProvider extends NetworkTileProvider {
  CampusMapTileProvider() : this._(Client());

  CampusMapTileProvider._(Client client)
    : _client = client,
      super(
        httpClient: client,
        silenceExceptions: true,
        cachingProvider: BuiltInMapCachingProvider.getOrCreateInstance(
          maxCacheSize: 64 * 1024 * 1024,
        ),
      );

  final Client _client;

  @override
  Future<void> dispose() async {
    _client.close();
    await super.dispose();
  }
}
