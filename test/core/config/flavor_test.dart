import 'package:flutter_env_flavor/core/config/app_config.dart';
import 'package:flutter_env_flavor/core/config/flavor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Flavor.fromName', () {
    test('finds each flavor by its native name', () {
      for (final flavor in Flavor.values) {
        expect(Flavor.fromName(flavor.name), flavor);
      }
    });

    test('uses development when no flavor is given', () {
      expect(Flavor.fromName(null), Flavor.development);
    });

    test('rejects an unknown flavor', () {
      expect(() => Flavor.fromName('unknown'), throwsArgumentError);
    });
  });

  for (final flavor in Flavor.values) {
    test('${flavor.name} has a config with a valid base URL', () async {
      final environment = await loadEnvironment(flavor);

      expect(Uri.parse(environment.baseUrl).isAbsolute, isTrue);
    });
  }
}
