import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chatApp/market/data/repositories/clients/customer_request_repository.dart';
import 'package:chatApp/market/data/web/clients/ustomer_request_web_service.dart';

import 'customer_request_state.dart';

class CustomerRequestCubit extends Cubit<CustomerRequestState> {
  final CustomerRequestRepository repository;

  CustomerRequestCubit({required this.repository})
    : super(const CustomerRequestInitial());

  // ============================================================
  // إنشاء طلب شراء
  // ============================================================

  Future<void> createCustomerRequest({
    required int listingId,
    required int quantity,
    String? city,
    String? district,
    String? address,
    double? lat,
    double? lng,
    String? notes,
  }) async {
    emit(const CustomerRequestCreateLoading());

    try {
      final request = await repository.createCustomerRequest(
        listingId: listingId,
        quantity: quantity,
        city: city,
        district: district,
        address: address,
        lat: lat,
        lng: lng,
        notes: notes,
      );

      emit(CustomerRequestCreateSuccess(request: request));
    } catch (e) {
      emit(CustomerRequestCreateError(message: _cleanErrorMessage(e)));
    }
  }

  // ============================================================
  // جلب طلبات الزبون
  // ============================================================

  Future<void> getCustomerRequests({String? status}) async {
    emit(const CustomerRequestsLoading());

    try {
      final requests = await repository.getCustomerRequests(status: status);

      emit(CustomerRequestsSuccess(requests: requests));
    } catch (e) {
      emit(CustomerRequestsError(message: _cleanErrorMessage(e)));
    }
  }

  // ============================================================
  // جلب طلب واحد
  // ============================================================

  Future<void> getCustomerRequest(int id) async {
    emit(const CustomerRequestDetailsLoading());

    try {
      final request = await repository.getCustomerRequest(id);

      emit(CustomerRequestDetailsSuccess(request: request));
    } catch (e) {
      emit(CustomerRequestDetailsError(message: _cleanErrorMessage(e)));
    }
  }

  // ============================================================
  // إلغاء الطلب
  // ============================================================

  Future<void> cancelCustomerRequest(int id) async {
    emit(const CustomerRequestCancelLoading());

    try {
      final request = await repository.cancelCustomerRequest(id);

      emit(CustomerRequestCancelSuccess(request: request));
    } catch (e) {
      emit(CustomerRequestCancelError(message: _cleanErrorMessage(e)));
    }
  }

  // ============================================================
  // تنظيف رسالة الخطأ
  // ============================================================

  String _cleanErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }

    return message;
  }
}
