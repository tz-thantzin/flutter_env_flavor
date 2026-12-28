/// The build flavors of the app.
///
/// Each name matches a Gradle product flavor on Android and an Xcode scheme on
/// iOS, so it is also the value to pass to `--flavor`.
enum Flavor {
  development(title: 'Flutter Dev App'),
  staging(title: 'Flutter Staging App'),
  production(title: 'Flutter App');

  const Flavor({required this.title});

  /// Returns the flavor called [name], or [development] when [name] is null.
  ///
  /// The name is null when the app runs without `--flavor`. An unknown name
  /// throws an [ArgumentError], so a build never starts with the wrong config.
  factory Flavor.fromName(String? name) =>
      name == null ? development : values.byName(name);

  final String title;

  String get configAsset => 'assets/configs/$name.configs.json';
}
