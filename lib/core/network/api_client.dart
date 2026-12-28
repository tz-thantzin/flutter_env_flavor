import 'dart:async';
import 'dart:convert';

import 'package:flutter_env_flavor/core/config/app_config.dart';
import 'package:flutter_env_flavor/core/error/app_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final apiClientProvider = Provider<ApiClient>((ref) {
  final httpClient = http.Client();
  ref.onDispose(httpClient.close);

  return ApiClient(
    baseUrl: ref.watch(environmentProvider).baseUrl,
    httpClient: httpClient,
  );
});

/// Sends requests to the API of the current flavor.
///
/// Expected failures are reported as an [AppException].
class ApiClient {
  ApiClient({
    required String baseUrl,
    required http.Client httpClient,
    Duration timeout = const Duration(seconds: 15),
  }) : _baseUri = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
       _httpClient = httpClient,
       _timeout = timeout;

  final Uri _baseUri;
  final http.Client _httpClient;
  final Duration _timeout;

  /// Returns the decoded JSON body of [path], which is relative to the base URL
  /// and has no leading slash.
  Future<Object?> get(String path) async {
    final http.Response response;
    try {
      response = await _httpClient
          .get(
            _baseUri.resolve(path),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(_timeout);
    } on http.ClientException {
      throw const NetworkException();
    } on TimeoutException {
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(response.statusCode);
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const InvalidResponseException();
    }
  }
}
