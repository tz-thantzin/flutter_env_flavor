import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_env_flavor/core/network/api_service.dart';

void main() {
  test('uses the configured base URL when fetching posts', () async {
    late Uri requestedUri;
    final client = MockClient((request) async {
      requestedUri = request.url;
      return http.Response('[]', 200);
    });
    final service = ApiService(
      baseUrl: 'https://staging.example.com/api',
      client: client,
      networkAvailable: () async => true,
    );

    final posts = await service.getPosts();

    expect(requestedUri, Uri.parse('https://staging.example.com/posts'));
    expect(posts, isEmpty);
  });

  test('accepts all successful HTTP status codes', () async {
    final client = MockClient(
      (_) async => http.Response(jsonEncode({'id': 101}), 201),
    );
    final service = ApiService(
      baseUrl: 'https://example.com',
      client: client,
      networkAvailable: () async => true,
    );

    final response = await service.createPost({'title': 'A post'});

    expect(response['id'], 101);
  });
}
