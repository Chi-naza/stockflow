import 'package:http/http.dart' as http;

/// Legacy lightweight endpoint ping helper kept from early prototype.
class HealthPingService {
  HealthPingService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<bool> pingEndpoint(Uri uri) async {
    try {
      final response = await _client
          .head(uri)
          .timeout(const Duration(seconds: 4));
      return response.statusCode >= 200 && response.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _client.close();
  }
}
