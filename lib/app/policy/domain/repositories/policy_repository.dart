import '/app/policy/domain/entities/interstitial_policy_entity.dart';
import '/app/policy/domain/entities/reminder_policy_entity.dart';

/// Levers read from Remote Config: the timing of ads and reminders and the card
/// of our other game, never game rules or scores.
abstract class PolicyRepository {
  /// Applies the values fetched at the previous start and fetches new ones
  /// in the background, so values never change in the middle of a session.
  /// Never throws: offline, the defaults stay.
  Future<void> initialize();

  InterstitialPolicyEntity get interstitial;

  ReminderPolicyEntity get reminder;

  /// The card that recommends our other game, on or off for everyone.
  bool get otherGameCardOn;

  /// Locked categories, on or off for everyone (off = all are open).
  bool get categoryLocksOn;
}
