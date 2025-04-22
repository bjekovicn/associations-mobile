import 'package:injectable/injectable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

@singleton
class AppConfig {
  final String baseUrl;

  AppConfig({
    required this.baseUrl,
  });

  @factoryMethod
  factory AppConfig.fromEnv() {
    return AppConfig(
      baseUrl: dotenv.env['BASE_URL'] ?? '',
    );
  }
}
