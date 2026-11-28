import 'package:chatApp/market/data/models/analytics/analytics_model.dart';

 
abstract class AnalyticsState {}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsSuccess extends AnalyticsState {
  final AnalyticsModel analytics;
  final String period;

  AnalyticsSuccess({required this.analytics, required this.period});
}

class AnalyticsError extends AnalyticsState {
  final String message;

  AnalyticsError(this.message);
}
