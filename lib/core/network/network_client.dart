import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';

class NetworkClient {
  final http.Client _client;

  NetworkClient({http.Client? client}) : _client = client ?? http.Client();

  Future<http.Response> get(Uri uri, {Map<String, String>? headers}) {
    return _client
        .get(uri, headers: headers)
        .timeout(AppConstants.defaultNetworkTimeout);
  }

  Future<http.Response> post(
    Uri uri, {
    Map<String, String>? headers,
    Object? body,
  }) {
    return _client
        .post(uri, headers: headers, body: body)
        .timeout(AppConstants.defaultNetworkTimeout);
  }

  void close() {
    _client.close();
  }
}
