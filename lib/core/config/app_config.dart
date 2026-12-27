import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:injectable/injectable.dart';

@singleton
class AppConfig {
  final String baseUrl;
  final String googlePlayUrl;
  final String interstitialId;
  final String bannerId;
  final String rewardedId;

  AppConfig({
    required this.baseUrl,
    required this.googlePlayUrl,
    required this.interstitialId,
    required this.bannerId,
    required this.rewardedId,
  });

  @factoryMethod
  factory AppConfig.fromEnv() {
    const requiredKeys = [
      'BASE_URL',
      'GOOGLE_PLAY_URL',
      'INTERSTITIAL_ID',
      'BANNER_ID',
      'REWARDED_ID',
    ];

    for (var key in requiredKeys) {
      if (!dotenv.env.containsKey(key)) {
        throw StateError('Missing required environment variable: $key');
      }
    }

    return AppConfig(
      baseUrl: dotenv.env['BASE_URL']!,
      googlePlayUrl: dotenv.env['GOOGLE_PLAY_URL']!,
      interstitialId: dotenv.env['INTERSTITIAL_ID']!,
      bannerId: dotenv.env['BANNER_ID']!,
      rewardedId: dotenv.env['REWARDED_ID']!,
    );
  }
}
