import '/app/policy/domain/entities/interstitial_policy.dart';
import '/app/policy/domain/entities/reminder_policy.dart';

/// Timing levers read from Remote Config. Only timing of ads and reminders,
/// never game rules or scores.
abstract class PolicyRepository {
  /// Applies the values fetched at the previous start and fetches new ones
  /// in the background, so values never change in the middle of a session.
  /// Never throws: offline, the defaults stay.
  Future<void> initialize();

  InterstitialPolicy get interstitial;

  ReminderPolicy get reminder;
}
