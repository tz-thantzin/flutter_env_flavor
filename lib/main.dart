import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter/widgets.dart';
import 'package:flutter_env_flavor/app.dart';
import 'package:flutter_env_flavor/core/config/app_config.dart';
import 'package:flutter_env_flavor/core/config/flavor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final flavor = Flavor.fromName(appFlavor);
  final environment = await loadEnvironment(flavor);

  runApp(
    ProviderScope(
      overrides: [
        flavorProvider.overrideWithValue(flavor),
        environmentProvider.overrideWithValue(environment),
      ],
      child: const App(),
    ),
  );
}
