enum Flavor { development, staging, production }

extension FlavorDetails on Flavor {
  String get title => switch (this) {
    Flavor.development => 'Flutter Dev App',
    Flavor.staging => 'Flutter Staging App',
    Flavor.production => 'Flutter App',
  };

  String get configAsset => 'assets/configs/$name.configs.json';
}

class F {
  static Flavor appFlavor = Flavor.development;

  static String get name => appFlavor.name;

  static String get title => appFlavor.title;

  static String get envFileName => appFlavor.configAsset;
}
