import 'package:chatApp/market/Logic/cubit/customer_request_details_state.dart';
import 'package:chatApp/market/data/models/customer_request_details_model.dart';
import 'package:chatApp/market/data/repositories/customer_request_details_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerRequestDetailsCubit extends Cubit<CustomerRequestDetailsState> {
  final CustomerRequestDetailsRepository repository;

  CustomerRequestDetailsCubit({required this.repository})
    : super(CustomerRequestDetailsInitial());

  CustomerRequestDetailsModel? request;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ==============================
  // جلب تفاصيل الطلب
  // ==============================

  Future<void> loadRequest(int requestId) async {
    emit(CustomerRequestDetailsLoading());

    try {
      final token = await _getToken();

      if (token == null || token.isEmpty) {
        emit(
          CustomerRequestDetailsError('لم يتم العثور على رمز تسجيل الدخول.'),
        );
        return;
      }

      final result = await repository.getRequestDetails(requestId, token);

      request = result;

      emit(CustomerRequestDetailsLoaded(result));
    } catch (e) {
      emit(
        CustomerRequestDetailsError(
          e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  // ==============================
  // تحديث حالة الطلب
  // ==============================

  Future<bool> updateRequestStatus(int requestId, String status) async {
    try {
      final token = await _getToken();

      if (token == null || token.isEmpty) {
        emit(
          CustomerRequestDetailsError('لم يتم العثور على رمز تسجيل الدخول.'),
        );
        return false;
      }

      await repository.updateRequestStatus(requestId, status, token);

      // بعد نجاح التحديث نعيد جلب الطلب
      // حتى تظهر الحالة الجديدة مباشرة.
      await loadRequest(requestId);

      return true;
    } catch (e) {
      emit(
        CustomerRequestDetailsError(
          e.toString().replaceFirst('Exception: ', ''),
        ),
      );

      return false;
    }
  }
}
