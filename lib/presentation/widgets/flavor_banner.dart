import 'package:flutter/foundation.dart';
import 'package:flutter_env_flavor/core/config/flavor.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the name of the current flavor over [child] in debug builds.
class FlavorBanner extends StatelessWidget {
  const FlavorBanner({required this.flavor, required this.child, super.key});

  final Flavor flavor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return child;

    return Banner(
      location: BannerLocation.topStart,
      message: flavor.name,
      color: Colors.green.withAlpha(150),
      textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 10),
      child: child,
    );
  }
}
