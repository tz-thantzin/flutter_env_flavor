import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_env_flavor/app.dart';
import 'package:flutter_env_flavor/domain/entities/post.dart';
import 'package:flutter_env_flavor/domain/usecases/post_use_case.dart';
import 'package:flutter_env_flavor/domain/usecases/post_use_case_impl.dart';
import 'package:flutter_env_flavor/flavors.dart';

void main() {
  testWidgets('displays posts returned by the use case', (tester) async {
    F.appFlavor = Flavor.development;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postsUseCaseProvider.overrideWithValue(_FakePostsUseCase()),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Posts'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Refactored post'), findsOneWidget);
    expect(find.text('Loaded without a network request.'), findsOneWidget);
  });
}

class _FakePostsUseCase implements PostsUseCase {
  @override
  Future<List<Post>> fetchPosts() async => const [
    Post(
      userId: 1,
      id: 1,
      title: 'Refactored post',
      body: 'Loaded without a network request.',
    ),
  ];
}
