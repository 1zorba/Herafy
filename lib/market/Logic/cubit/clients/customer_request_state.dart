 
 
import 'package:chatApp/market/data/models/customersRequests/customer_request_model.dart';

abstract class CustomerRequestState {
  const CustomerRequestState();
}


// ============================================================
// الحالة الابتدائية
// ============================================================

class CustomerRequestInitial extends CustomerRequestState {
  const CustomerRequestInitial();
}


// ============================================================
// إنشاء طلب
// ============================================================

class CustomerRequestCreateLoading extends CustomerRequestState {
  const CustomerRequestCreateLoading();
}


class CustomerRequestCreateSuccess extends CustomerRequestState {
  final CustomerRequestModel request;

  const CustomerRequestCreateSuccess({
    required this.request,
  });
}


class CustomerRequestCreateError extends CustomerRequestState {
  final String message;

  const CustomerRequestCreateError({
    required this.message,
  });
}


// ============================================================
// جلب الطلبات
// ============================================================

class CustomerRequestsLoading extends CustomerRequestState {
  const CustomerRequestsLoading();
}


class CustomerRequestsSuccess extends CustomerRequestState {
  final List<CustomerRequestModel> requests;

  const CustomerRequestsSuccess({
    required this.requests,
  });
}


class CustomerRequestsError extends CustomerRequestState {
  final String message;

  const CustomerRequestsError({
    required this.message,
  });
}


// ============================================================
// تفاصيل طلب
// ============================================================

class CustomerRequestDetailsLoading extends CustomerRequestState {
  const CustomerRequestDetailsLoading();
}


class CustomerRequestDetailsSuccess extends CustomerRequestState {
  final CustomerRequestModel request;

  const CustomerRequestDetailsSuccess({
    required this.request,
  });
}


class CustomerRequestDetailsError extends CustomerRequestState {
  final String message;

  const CustomerRequestDetailsError({
    required this.message,
  });
}


// ============================================================
// إلغاء الطلب
// ============================================================

class CustomerRequestCancelLoading extends CustomerRequestState {
  const CustomerRequestCancelLoading();
}


class CustomerRequestCancelSuccess extends CustomerRequestState {
  final CustomerRequestModel request;

  const CustomerRequestCancelSuccess({
    required this.request,
  });
}


class CustomerRequestCancelError extends CustomerRequestState {
  final String message;

  const CustomerRequestCancelError({
    required this.message,
  });
}
 
