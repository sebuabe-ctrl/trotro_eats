enum Flavor { dev, prod }

class FlavorConfig {
  const FlavorConfig({required this.flavor, required this.appTitle});

  final Flavor flavor;
  final String appTitle;

  bool get isDev => flavor == Flavor.dev;
}

const isDevBuild = bool.fromEnvironment('DEV_TOOLS');
