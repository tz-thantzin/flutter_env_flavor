import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_env_flavor/data/repositories/post_repository_impl.dart';
import 'package:flutter_env_flavor/domain/usecases/post_use_case.dart';

import '../entities/post.dart';
import '../repositories/post_repository.dart';

final postsUseCaseProvider = Provider.autoDispose<PostsUseCase>(
  (ref) => PostsUseCaseImpl(ref.watch(postRepositoryProvider)),
);

class PostsUseCaseImpl extends PostsUseCase {
  final PostRepository repository;

  PostsUseCaseImpl(this.repository);

  @override
  Future<List<Post>> fetchPosts() => repository.fetchPosts();
}
