import 'package:flutter_env_flavor/app.dart';
import 'package:flutter_env_flavor/core/config/app_config.dart';
import 'package:flutter_env_flavor/core/config/flavor.dart';
import 'package:flutter_env_flavor/core/error/app_exception.dart';
import 'package:flutter_env_flavor/data/repositories/remote_post_repository.dart';
import 'package:flutter_env_flavor/domain/entities/post.dart';
import 'package:flutter_env_flavor/domain/repositories/post_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late _FakePostRepository repository;

  setUp(() => repository = _FakePostRepository());

  Future<void> pumpApp(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        flavorProvider.overrideWithValue(Flavor.staging),
        postRepositoryProvider.overrideWithValue(repository),
      ],
      child: const App(),
    ),
  );

  testWidgets('shows a spinner, then the posts', (tester) async {
    await pumpApp(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Post 1'), findsOneWidget);
  });

  testWidgets('shows the current flavor in debug builds', (tester) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate((w) => w is Banner && w.message == 'staging'),
      findsOneWidget,
    );
  });

  testWidgets('explains a failure and loads the posts on retry', (
    tester,
  ) async {
    repository.error = const NetworkException();
    await pumpApp(tester);
    await tester.pumpAndSettle();
    expect(find.text(const NetworkException().message), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Post 2'), findsOneWidget);
  });

  testWidgets('loads new posts on pull to refresh', (tester) async {
    await pumpApp(tester);
    await tester.pumpAndSettle();

    await tester.fling(find.text('Post 1'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Post 2'), findsOneWidget);
  });
}

/// Returns one post, numbered by how many times the posts were requested.
class _FakePostRepository implements PostRepository {
  AppException? error;
  int _requests = 0;

  @override
  Future<List<Post>> fetchPosts() async {
    _requests++;
    if (error case final error?) throw error;
    return [Post(userId: 1, id: 1, title: 'Post $_requests', body: 'Body')];
  }
}
