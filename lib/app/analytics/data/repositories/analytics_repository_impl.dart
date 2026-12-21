import 'dart:developer' as developer;
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:injectable/injectable.dart';
import '/app/analytics/domain/entities/analytics_event_entity.dart';
import '/app/analytics/domain/repositories/analytics_repository.dart';

@LazySingleton(as: AnalyticsRepository)
class AnalyticsRepositoryImpl implements AnalyticsRepository {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  AnalyticsRepositoryImpl();

  @override
  void log(AnalyticsEventEntity event) {
    _analytics
        .logEvent(name: event.name, parameters: event.params)
        .catchError((Object e) => developer.log('[ANALYTICS ERROR] $e'));
  }

  @override
  void setUserProperty(String name, String value) {
    _analytics
        .setUserProperty(name: name, value: value)
        .catchError((Object e) => developer.log('[ANALYTICS ERROR] $e'));
  }
}
