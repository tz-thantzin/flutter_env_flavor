import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_env_flavor/core/config/environment.dart';
import 'package:flutter_env_flavor/core/config/flavor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The flavor the app is running as. Overridden in `main`.
final flavorProvider = Provider<Flavor>(
  (ref) => throw UnimplementedError('flavorProvider must be overridden'),
);

/// The settings of the current flavor. Overridden in `main`.
final environmentProvider = Provider<Environment>(
  (ref) => throw UnimplementedError('environmentProvider must be overridden'),
);

/// Reads the JSON config file of [flavor].
Future<Environment> loadEnvironment(Flavor flavor) async {
  final source = await rootBundle.loadString(flavor.configAsset);
  return Environment.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
