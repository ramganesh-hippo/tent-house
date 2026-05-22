// lib/data/models/booking_model.dart

import 'package:intl/intl.dart';

class BookingModel {
  final String id;
  final String userId;
  final String userName;
  final String userPhone;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String itemId;
  final String itemName;
  final String itemCategory;
  final String categoryId;
  final int quantity;
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final double pricePerDay;
  final double totalAmount;
  final String status; // pending, confirmed, cancelled, completed
  final String? notes;
  final String city;
  final String selectedSpec;   // '' if item has no spec
  final bool deliveryRequested;
  final double deliveryCharge; // 0 if not requested
  final String orderId;        // groups multiple bookings from one cart checkout
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.itemId,
    required this.itemName,
    required this.itemCategory,
    required this.categoryId,
    required this.quantity,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.pricePerDay,
    required this.totalAmount,
    required this.status,
    this.notes,
    required this.city,
    this.selectedSpec = '',
    this.deliveryRequested = false,
    this.deliveryCharge = 0,
    this.orderId = '',
    required this.createdAt,
    required this.updatedAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userPhone: map['userPhone'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerPhone: map['ownerPhone'] ?? '',
      itemId: map['itemId'] ?? '',
      itemName: map['itemName'] ?? '',
      itemCategory: map['itemCategory'] ?? '',
      categoryId: map['categoryId'] ?? '',
      quantity: map['quantity'] ?? 1,
      startDate: DateTime.fromMillisecondsSinceEpoch(map['startDate']),
      endDate: DateTime.fromMillisecondsSinceEpoch(map['endDate']),
      totalDays: map['totalDays'] ?? 1,
      pricePerDay: (map['pricePerDay'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: map['status'] ?? 'pending',
      notes: map['notes'],
      city: map['city'] ?? '',
      selectedSpec: map['selectedSpec'] ?? '',
      deliveryRequested: map['deliveryRequested'] ?? false,
      deliveryCharge: (map['deliveryCharge'] ?? 0).toDouble(),
      orderId: map['orderId'] ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
          map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
          map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'userPhone': userPhone,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerPhone': ownerPhone,
      'itemId': itemId,
      'itemName': itemName,
      'itemCategory': itemCategory,
      'categoryId': categoryId,
      'quantity': quantity,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate.millisecondsSinceEpoch,
      'totalDays': totalDays,
      'pricePerDay': pricePerDay,
      'totalAmount': totalAmount,
      'status': status,
      'notes': notes,
      'city': city,
      'selectedSpec': selectedSpec,
      'deliveryRequested': deliveryRequested,
      'deliveryCharge': deliveryCharge,
      'orderId': orderId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  bool conflictsWith(DateTime start, DateTime end) {
    if (status == 'cancelled') return false;
    return !(endDate.isBefore(start) || startDate.isAfter(end));
  }

  String get startDateFormatted => DateFormat('d MMM yyyy').format(startDate);
  String get endDateFormatted => DateFormat('d MMM yyyy').format(endDate);
  String get startTimeFormatted => DateFormat('hh:mm a').format(startDate);
  String get endTimeFormatted => DateFormat('hh:mm a').format(endDate);

  BookingModel copyWith({String? status}) {
    return BookingModel(
      id: id,
      userId: userId,
      userName: userName,
      userPhone: userPhone,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerPhone: ownerPhone,
      itemId: itemId,
      itemName: itemName,
      itemCategory: itemCategory,
      categoryId: categoryId,
      quantity: quantity,
      startDate: startDate,
      endDate: endDate,
      totalDays: totalDays,
      pricePerDay: pricePerDay,
      totalAmount: totalAmount,
      status: status ?? this.status,
      notes: notes,
      city: city,
      selectedSpec: selectedSpec,
      deliveryRequested: deliveryRequested,
      deliveryCharge: deliveryCharge,
      orderId: orderId,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
