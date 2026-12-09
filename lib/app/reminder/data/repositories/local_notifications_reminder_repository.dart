import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fpdart/fpdart.dart';
import 'package:injectable/injectable.dart';
import 'package:material_ui/material_ui.dart' show Locale;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/core/error_handling/failure.dart';
import '/core/error_handling/failure_mapper.dart';
import '/core/gen/l10n/app_localizations.dart';

/// Reminders as local notifications: no server, planned all at once with
/// their own ids, cancelled and planned again on every visit.
@LazySingleton(as: ReminderRepository)
class LocalNotificationsReminderRepository implements ReminderRepository {
  static const String _enabledKey = 'reminders_enabled';
  static const String _askedKey = 'notification_permission_asked';
  static const String _channelId = 'reminders';
  static const String _icon = '@drawable/ic_notification';

  final SharedPreferences _prefs;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<void> _opened = StreamController<void>.broadcast();
  Future<void>? _ready;

  LocalNotificationsReminderRepository(this._prefs);

  /// Started once, on first use. Times are absolute, so the UTC zone of the
  /// timezone package is enough: DateTime already carries the local hour.
  Future<void> _initialize() {
    return _ready ??= _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (_) => _opened.add(null),
    );
  }

  @override
  Stream<void> get opened => _opened.stream;

  @override
  Future<bool> launchedFromReminder() async {
    try {
      await _initialize();
      final launch = await _plugin.getNotificationAppLaunchDetails();
      return launch?.didNotificationLaunchApp ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  bool get enabled => _prefs.getBool(_enabledKey) ?? true;

  @override
  Future<void> setEnabled(bool value) => _prefs.setBool(_enabledKey, value);

  @override
  bool get permissionAsked => _prefs.getBool(_askedKey) ?? false;

  @override
  Future<bool> requestPermission() async {
    try {
      await _initialize();
      await _prefs.setBool(_askedKey, true);
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        return await ios.requestPermissions(alert: true, sound: true) ?? false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<Either<Failure, Unit>> schedule({
    required List<DateTime> times,
    required String language,
  }) async {
    try {
      await _initialize();
      await _plugin.cancelAll();
      final l10n = lookupAppLocalizations(Locale(language));
      final titles = [
        l10n.reminderTitle1,
        l10n.reminderTitle2,
        l10n.reminderTitle3,
      ];
      final bodies = [
        l10n.reminderBody1,
        l10n.reminderBody2,
        l10n.reminderBody3
      ];
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.reminderChannelName,
          channelDescription: l10n.reminderChannelDescription,
          icon: _icon,
        ),
        iOS: const DarwinNotificationDetails(),
      );
      final now = DateTime.now();
      for (var i = 0; i < times.length; i++) {
        if (!times[i].isAfter(now)) {
          continue;
        }
        await _plugin.zonedSchedule(
          id: i,
          scheduledDate: tz.TZDateTime.from(times[i], tz.UTC),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: titles[i % titles.length],
          body: bodies[i % bodies.length],
        );
      }
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> cancelAll() async {
    try {
      await _initialize();
      await _plugin.cancelAll();
      return right(unit);
    } catch (e) {
      return left(FailureMapper.fromException(e));
    }
  }
}
