import 'package:fpdart/fpdart.dart';
import '/core/error_handling/failure.dart';

/// Local notifications that bring back a player who stays away.
abstract class ReminderRepository {
  /// True when the app was started by tapping a reminder.
  Future<bool> launchedFromReminder();

  /// Fires when a reminder is tapped while the app is running.
  Stream<void> get opened;

  /// The player's own switch in the settings (on by default).
  bool get enabled;
  Future<void> setEnabled(bool value);

  /// True once the system was asked for permission to show notifications.
  bool get permissionAsked;

  /// Asks the system once (Android 13+, iOS). Returns whether it was granted.
  Future<bool> requestPermission();

  /// Cancels every planned reminder and plans one at each of [times],
  /// with texts in [language].
  Future<Either<Failure, Unit>> schedule({
    required List<DateTime> times,
    required String language,
  });

  Future<Either<Failure, Unit>> cancelAll();
}
