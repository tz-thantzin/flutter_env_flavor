import 'dart:convert';

import 'package:flutter/services.dart';

import '../../flavors.dart';
import '../config/environment.dart';

class FlavorManager {
  static late Environment environment;

  static Future<void> initialize(Flavor flavor) async {
    final configFile = await rootBundle.loadString(flavor.configAsset);
    environment = Environment.fromJson(
      json.decode(configFile) as Map<String, dynamic>,
    );
  }
}
