 
import 'package:chatApp/market/data/models/customer_request_details_model.dart';

abstract class CustomerRequestDetailsState {}

class CustomerRequestDetailsInitial
    extends CustomerRequestDetailsState {}

class CustomerRequestDetailsLoading
    extends CustomerRequestDetailsState {}

class CustomerRequestDetailsLoaded
    extends CustomerRequestDetailsState {
  final CustomerRequestDetailsModel request;

  CustomerRequestDetailsLoaded(
    this.request,
  );
}

class CustomerRequestDetailsError
    extends CustomerRequestDetailsState {
  final String message;

  CustomerRequestDetailsError(
    this.message,
  );
}
