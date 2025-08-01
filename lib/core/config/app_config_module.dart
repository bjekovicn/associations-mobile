import 'package:injectable/injectable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

@singleton
class AppConfig {
  final String baseUrl;
  final String googlePlayUrl;

  AppConfig({
    required this.baseUrl,
    required this.googlePlayUrl,
  });

  @factoryMethod
  factory AppConfig.fromEnv() {
    return AppConfig(
      baseUrl: dotenv.env['BASE_URL'] ?? '',
      googlePlayUrl: dotenv.env['GOOGLE_PLAY_URL'] ?? '',
    );
  }
}
