  
import 'package:chatApp/market/data/models/customersRequests/customer_request_model.dart';
import 'package:chatApp/market/data/web/clients/ustomer_request_web_service.dart';

 
class CustomerRequestRepository {
  final CustomerRequestWebService webService;

  CustomerRequestRepository({
    required this.webService,
  });

  // ============================================================
  // إنشاء طلب شراء
  // ============================================================

  Future<CustomerRequestModel> createCustomerRequest({
    required int listingId,
    required int quantity,
    String? city,
    String? district,
    String? address,
    double? lat,
    double? lng,
    String? notes,
  }) async {
    return await webService.createCustomerRequest(
      listingId: listingId,
      quantity: quantity,
      city: city,
      district: district,
      address: address,
      lat: lat,
      lng: lng,
      notes: notes,
    );
  }

  // ============================================================
  // جلب طلبات الزبون
  // ============================================================

  Future<List<CustomerRequestModel>> getCustomerRequests({
    String? status,
  }) async {
    return await webService.getCustomerRequests(
      status: status,
    );
  }

  // ============================================================
  // جلب طلب واحد
  // ============================================================

  Future<CustomerRequestModel> getCustomerRequest(
    int id,
  ) async {
    return await webService.getCustomerRequest(id);
  }

  // ============================================================
  // إلغاء الطلب
  // ============================================================

  Future<CustomerRequestModel> cancelCustomerRequest(
    int id,
  ) async {
    return await webService.cancelCustomerRequest(id);
  }
}
 
