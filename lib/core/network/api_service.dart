import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/flavor_manager.dart';
import 'base_api.dart';

final apiServiceProvider = Provider.autoDispose<ApiService>((ref) {
  final service = ApiService(baseUrl: FlavorManager.environment.baseUrl);
  ref.onDispose(service.dispose);
  return service;
});

class ApiService extends BaseApi {
  ApiService({required String baseUrl, super.client, super.networkAvailable})
    : _baseUri = Uri.parse(baseUrl);

  final Uri _baseUri;

  Uri _uri(String path) => _baseUri.resolve(path);

  Future<List<dynamic>> getPosts() {
    return request(
      call: () => client.get(
        _uri('/posts'),
        headers: const {'Accept': 'application/json'},
      ),
      parser: (json) => json as List<dynamic>,
    );
  }

  Future<Map<String, dynamic>> getPostById(int id) {
    return request(
      call: () => client.get(_uri('/posts/$id')),
      parser: (json) => json as Map<String, dynamic>,
    );
  }

  Future<Map<String, dynamic>> createPost(Map<String, dynamic> body) {
    return request(
      call: () => client.post(
        _uri('/posts'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
      parser: (json) => json as Map<String, dynamic>,
    );
  }
}
