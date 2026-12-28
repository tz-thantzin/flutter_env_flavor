import 'package:flutter_env_flavor/data/repositories/remote_post_repository.dart';
import 'package:flutter_env_flavor/domain/entities/post.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final postsViewModelProvider =
    AsyncNotifierProvider.autoDispose<PostsViewModel, List<Post>>(
      PostsViewModel.new,
      // The page has its own retry button, so failures are shown right away.
      retry: (_, _) => null,
    );

class PostsViewModel extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() => ref.watch(postRepositoryProvider).fetchPosts();

  /// Loads the posts again and completes when the new state is ready.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The page already shows this failure through the provider state.
    }
  }
}
