import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import '/app/other_games/data/services/other_games_local_service.dart';
import '/app/other_games/domain/repositories/other_games_repository.dart';

@LazySingleton(as: OtherGamesRepository)
class OtherGamesRepositoryImpl implements OtherGamesRepository {
  /// The referrer shows in Play Console how many installs came from the card.
  static final Uri storeUri = Uri.https(
    'play.google.com',
    '/store/apps/details',
    {
      'id': 'com.nb.trainswitcher',
      'referrer': 'utm_source=associations&utm_medium=app&utm_campaign=home_card',
    },
  );

  final OtherGamesLocalService _storage;

  OtherGamesRepositoryImpl(this._storage);

  @override
  bool get isAvailable =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  bool get cardClosed => _storage.cardClosed;

  @override
  Future<void> closeCard() => _storage.setCardClosed(true);

  @override
  Future<bool> openStore() async {
    try {
      return await launchUrl(storeUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      log('Opening the other game failed: $e');
      return false;
    }
  }
}
