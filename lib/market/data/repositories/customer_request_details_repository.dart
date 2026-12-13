 
import 'package:chatApp/market/data/models/customer_request_details_model.dart';
import 'package:chatApp/market/data/web/customer_request_details_web_service.dart';

class CustomerRequestDetailsRepository {
  final CustomerRequestDetailsWebService webService;

  CustomerRequestDetailsRepository({
    required this.webService,
  });

  Future<CustomerRequestDetailsModel>
      getRequestDetails(
    int requestId,
    String token,
  ) async {
    final response =
        await webService.getRequestDetails(
      requestId,
      token,
    );

    final dynamic data =
        response['data'];

    if (data is! Map) {
      throw Exception(
        'بيانات الطلب غير صحيحة.',
      );
    }

    return CustomerRequestDetailsModel
        .fromJson(
      Map<String, dynamic>.from(
        data,
      ),
    );
  }

  Future<Map<String, dynamic>> updateRequestStatus(
  int requestId,
  String status,
  String token,
) async {
  return await webService.updateRequestStatus(
    requestId,
    status,
    token,
  );
}
}

