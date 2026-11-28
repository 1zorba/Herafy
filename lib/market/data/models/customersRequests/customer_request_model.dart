import 'package:chatApp/market/data/models/customersRequests/UserRequestModel.dart';
import 'package:chatApp/market/data/models/markets/market_listing_model.dart';

class CustomerRequestModel {
  final int id;
  final int customerId;
  final int sellerId;
  final int listingId;

  final int quantity;
  final double unitPrice;
  final double totalPrice;

  final String status;

  final String? city;
  final String? district;
  final String? address;

  final double? lat;
  final double? lng;

  final String? notes;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  final UserRequestModel? customer;
  final UserRequestModel? seller;
  final MarketListing? listing;

  CustomerRequestModel({
    required this.id,
    required this.customerId,
    required this.sellerId,
    required this.listingId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.status,
    this.city,
    this.district,
    this.address,
    this.lat,
    this.lng,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.customer,
    this.seller,
    this.listing,
  });

  factory CustomerRequestModel.fromJson(Map<String, dynamic> json) {
    return CustomerRequestModel(
      id: _toInt(json['id']),
      customerId: _toInt(json['customer_id']),
      sellerId: _toInt(json['seller_id']),
      listingId: _toInt(json['listing_id']),

      quantity: _toInt(json['quantity']),
      unitPrice: _toDouble(json['unit_price']),
      totalPrice: _toDouble(json['total_price']),

      status: json['status']?.toString() ?? 'pending',

      city: json['city']?.toString(),
      district: json['district']?.toString(),
      address: json['address']?.toString(),

      lat: json['lat'] == null ? null : _toDouble(json['lat']),
      lng: json['lng'] == null ? null : _toDouble(json['lng']),

      notes: json['notes']?.toString(),

      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),

      customer: json['customer'] is Map<String, dynamic>
          ? UserRequestModel.fromJson(json['customer'])
          : null,

      seller: json['seller'] is Map<String, dynamic>
          ? UserRequestModel.fromJson(json['seller'])
          : null,

      listing: json['listing'] is Map<String, dynamic>
          ? MarketListing.fromJson(json['listing'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'seller_id': sellerId,
      'listing_id': listingId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
      'status': status,
      'city': city,
      'district': district,
      'address': address,
      'lat': lat,
      'lng': lng,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'customer': customer?.toJson(),
      'seller': seller?.toJson(),
      'listing': listing?.toJson(),
    };
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is int) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) {
      return null;
    }

    return DateTime.tryParse(value.toString());
  }
}
