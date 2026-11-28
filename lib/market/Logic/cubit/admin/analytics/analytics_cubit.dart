import 'package:chatApp/market/data/repositories/admin/analytics/analytics_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'analytics_state.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  final AnalyticsRepository repository;

  AnalyticsCubit({required this.repository}) : super(AnalyticsInitial());

  Future<void> getAnalytics({String period = '30d'}) async {
    emit(AnalyticsLoading());

    try {
      final analytics = await repository.getAnalytics(period);

      emit(AnalyticsSuccess(analytics: analytics, period: period));
    } catch (e) {
      emit(AnalyticsError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
