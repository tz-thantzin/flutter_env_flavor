import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../exceptions/app_exception.dart';
import '../exceptions/base_exception.dart';
import '../exceptions/network_exception.dart';
import '../utils/network_util.dart';

/// Base class for all API calls using [http].
abstract class BaseApi {
  BaseApi({http.Client? client, Future<bool> Function()? networkAvailable})
    : client = client ?? http.Client(),
      _networkAvailable = networkAvailable ?? NetworkUtil.isNetworkAvailable;

  final http.Client client;
  final Future<bool> Function() _networkAvailable;

  /// Safely executes an API call with network check, error handling and JSON parsing.
  Future<T> request<T>({
    required Future<http.Response> Function() call,
    required T Function(dynamic json) parser,
  }) async {
    // 1. Check connectivity
    if (!await _networkAvailable()) {
      throw NetworkException('No internet connection');
    }

    try {
      // 2. Perform request
      final response = await call();

      // 3. Handle success
      if (response.statusCode >= HttpStatus.ok &&
          response.statusCode < HttpStatus.multipleChoices) {
        final dynamic decoded = response.body.isNotEmpty
            ? jsonDecode(response.body)
            : null;
        return parser(decoded);
      }

      // 4. Handle server errors
      throw AppException(
        message: 'Request failed [${response.statusCode}]',
        code: response.statusCode,
        details: response.body,
      );
    } catch (error, stack) {
      if (kDebugMode) {
        log('API request error', error: error, stackTrace: stack);
      }

      if (error is BaseException) rethrow;

      throw AppException(message: error.toString());
    }
  }

  /// Dispose of the underlying HTTP client.
  void dispose() {
    client.close();
  }
}
