import 'package:flutter_env_flavor/domain/entities/post.dart';

abstract interface class PostRepository {
  Future<List<Post>> fetchPosts();
}
