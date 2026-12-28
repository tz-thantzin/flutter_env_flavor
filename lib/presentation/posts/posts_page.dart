import 'package:flutter_env_flavor/core/error/app_exception.dart';
import 'package:flutter_env_flavor/domain/entities/post.dart';
import 'package:flutter_env_flavor/presentation/posts/post_card.dart';
import 'package:flutter_env_flavor/presentation/posts/posts_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PostsPage extends ConsumerWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(postsViewModelProvider);
    final refresh = ref.read(postsViewModelProvider.notifier).refresh;

    return Scaffold(
      appBar: AppBar(title: const Text('Posts')),
      body: switch (posts) {
        AsyncValue(isLoading: false, :final error?) => _ErrorView(
          error: error,
          onRetry: refresh,
        ),
        // Also matches while refreshing, so the list stays on screen.
        AsyncValue(hasError: false, :final value?) => RefreshIndicator(
          onRefresh: refresh,
          child: _PostList(posts: value),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _PostList extends StatelessWidget {
  const _PostList({required this.posts});

  final List<Post> posts;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: posts.length,
      itemBuilder: (context, index) => PostCard(post: posts[index]),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final message = switch (error) {
      AppException(:final message) => message,
      _ => 'Something went wrong. Please try again.',
    };

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
