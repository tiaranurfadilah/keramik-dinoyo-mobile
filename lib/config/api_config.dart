
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _environment = String.fromEnvironment(
    'API_ENV',
    defaultValue: kDebugMode ? 'dev' : 'prod',
  );

  static const String _developmentBaseUrl = String.fromEnvironment(
    'API_DEV_BASE_URL',
  );

  static const String _productionBaseUrl = String.fromEnvironment(
    'API_PROD_BASE_URL',
    defaultValue:
        'https://keramik-dinoyo-be-express-production.up.railway.app/api',
  );

  static String get environment => _environment.trim().toLowerCase();

  static String get _selectedBaseUrl {
    switch (environment) {
      case 'dev':
        final override = _developmentBaseUrl.trim();

        if (override.isNotEmpty) {
          return override;
        }

        return switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'http://127.0.0.1:5050/api',
          TargetPlatform.android => 'http://10.0.2.2:5050/api',
          _ => 'http://127.0.0.1:5050/api',
        };

      case 'prod':
        return _productionBaseUrl.trim();

      default:
        return '';
    }
  }

  static bool get isProduction => environment == 'prod';

  static bool get isConfigured => isValidBaseUrl(
        _selectedBaseUrl,
        requireHttps: isProduction,
      );

  static bool isValidBaseUrl(
    String value, {
    bool requireHttps = false,
  }) {
    final uri = Uri.tryParse(value.trim());

    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        (requireHttps && uri.scheme != 'https')) {
      return false;
    }

    final normalizedPath =
        uri.path.replaceFirst(RegExp(r'/+$'), '');

    return normalizedPath == '/api';
  }

  static String get baseUrl {
    final value = _selectedBaseUrl
        .trim()
        .replaceFirst(RegExp(r'/+$'), '');

    if (!isValidBaseUrl(
      value,
      requireHttps: isProduction,
    )) {
      throw StateError(configurationError);
    }

    return value;
  }

  static String get configurationError {
    if (environment != 'dev' && environment != 'prod') {
      return 'API_ENV harus bernilai dev atau prod.';
    }

    if (environment == 'prod') {
      return 'URL API production tidak valid. Gunakan URL HTTPS Railway yang berakhiran /api.';
    }

    if (_developmentBaseUrl.trim().isNotEmpty) {
      return 'API_DEV_BASE_URL harus berupa URL backend development yang berakhiran /api.';
    }

    return 'URL backend development tidak valid. Atur API_DEV_BASE_URL dan akhiri dengan /api.';
  }

  static String resolveImageUrl(String image) {
    final trimmedImage = image.trim();

    if (trimmedImage.isEmpty) return '';

    final parsed = Uri.tryParse(trimmedImage);

    if (parsed != null &&
        (parsed.scheme == 'http' || parsed.scheme == 'https') &&
        parsed.host.isNotEmpty) {
      return trimmedImage;
    }

    final apiUri = Uri.parse(baseUrl);

    final origin = Uri(
      scheme: apiUri.scheme,
      host: apiUri.host,
      port: apiUri.hasPort ? apiUri.port : null,
    );

    final imagePath = trimmedImage.startsWith('/')
        ? trimmedImage
        : '/${trimmedImage.startsWith('uploads/') ? trimmedImage : 'uploads/$trimmedImage'}';

    return origin.resolve(imagePath).toString();
  }
}
