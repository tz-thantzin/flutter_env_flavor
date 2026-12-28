import 'package:flutter_env_flavor/core/network/api_client.dart';
import 'package:flutter_env_flavor/data/response/post_response.dart';
import 'package:flutter_env_flavor/domain/entities/post.dart';
import 'package:flutter_env_flavor/domain/repositories/post_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => RemotePostRepository(ref.watch(apiClientProvider)),
);

class RemotePostRepository implements PostRepository {
  const RemotePostRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<Post>> fetchPosts() async {
    final json = await _apiClient.get('posts') as List<dynamic>;

    return [
      for (final item in json)
        PostResponse.fromJson(item as Map<String, dynamic>).toEntity(),
    ];
  }
}
