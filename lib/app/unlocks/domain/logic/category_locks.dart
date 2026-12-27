import 'package:injectable/injectable.dart';

import '/app/associations/domain/entities/category_entity.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/unlocks/domain/repositories/unlocks_repository.dart';
import '/app/unlocks/domain/unlocks_limits.dart';

/// Says which categories are locked right now.
@lazySingleton
class CategoryLocks {
  final UnlocksRepository _unlocks;
  final PolicyRepository _policy;
  final SettingsRepository _settings;

  CategoryLocks(this._unlocks, this._policy, this._settings);

  /// The end of a running unlock, or null when the category is locked or
  /// never needs one.
  DateTime? openUntil(CategoryEntity category, {DateTime? now}) {
    if (!_policy.categoryLocksOn || !category.needsUnlock) {
      return null;
    }
    final until =
        _unlocks.unlockedUntil(category.id, language: _settings.language);
    if (until == null) {
      return null;
    }
    final left = until.difference(now ?? DateTime.now());
    // more time left than one ad gives: the clock was moved back
    if (left <= Duration.zero || left > UnlocksLimits.unlockDuration) {
      return null;
    }
    return until;
  }

  bool isLocked(CategoryEntity category, {DateTime? now}) =>
      _policy.categoryLocksOn &&
      category.needsUnlock &&
      openUntil(category, now: now) == null;
}
