enum AppEnvironment { dev, staging, prod }

class Environment {
  Environment._();

  static const AppEnvironment current = AppEnvironment.dev;

  static bool get isProduction => current == AppEnvironment.prod;
}
