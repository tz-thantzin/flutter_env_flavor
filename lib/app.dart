import 'package:flutter_env_flavor/core/config/app_config.dart';
import 'package:flutter_env_flavor/presentation/posts/posts_page.dart';
import 'package:flutter_env_flavor/presentation/widgets/flavor_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flavor = ref.watch(flavorProvider);

    return MaterialApp(
      title: flavor.title,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: FlavorBanner(flavor: flavor, child: const PostsPage()),
    );
  }
}
