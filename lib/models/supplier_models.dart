// amenities_supplier/models/supplier_models.dart (Modified to extend SupplierOrder from base Order)
import 'dart:convert';

import 'package:amenities_supplier/models/order.dart';
import 'package:uuid/uuid.dart';
import 'package:amenities_supplier/models/supplier.dart'; // Assuming existing Supplier model in your user app models
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Assuming this is where AsyncValue comes from

/// Represents the authentication details for a supplier.
/// This model is used for login purposes.
class SupplierAuth {
  final String email;
  final String password;
  final String? otp; // OTP for verification, if implemented

  SupplierAuth({
    required this.email,
    required this.password,
    this.otp,
  });

  factory SupplierAuth.fromJson(Map<String, dynamic> json) {
    return SupplierAuth(
      email: json['email'],
      password: json['password'],
      otp: json['otp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'otp': otp,
    };
  }
}

/// Represents an order from the supplier's perspective.
/// Extends the base Order model to include supplier-specific actions and fields.
class SupplierOrder extends Order {
  // Additional fields or methods specific to supplier's order view/management
  final String userName; // Name of the user who placed the order
  final String userPhoneNumber; // Phone number of the user
  final String? assignedDelivererName; // NEW: Name of the assigned deliverer

  SupplierOrder({
    required super.orderId,
    required super.userId,
    required super.supplierId,
    super.supplierLocationId, // Included super.supplierLocationId
    required super.category,
    required super.details,
    required super.deliveryAddress,
    required super.schedule,
    required super.instructions,
    required super.status,
    super.createdAt,
    super.estimatedDeliveryTime,
    super.paymentMethod,
    super.isRecurring,
    super.assignedDelivererId, // NEW: Pass to super
    required this.userName,
    required this.userPhoneNumber,
    this.assignedDelivererName, // NEW: Include in constructor
  });

  // NEW: Factory constructor to create SupplierOrder directly from JSON
// In supplier_models.dart

factory SupplierOrder.fromJson(Map<String, dynamic> json) {
  // Helper function to parse JSON strings if needed
  dynamic parseField(dynamic field) {
    if (field is String) {
      try {
        return jsonDecode(field);
      } catch (e) {
        return field; // Return original if not valid JSON
      }
    }
    return field;
  }

  // First, parse the base Order properties
  final order = Order.fromJson(json);

  // Parse fields that might be JSON strings
  final parsedDetails = parseField(json['details']);
  final parsedDeliveryAddress = parseField(json['delivery_address']);
  final parsedSchedule = parseField(json['schedule']);

  // Extract user details from the nested 'User' object
  final userJson = json['User'] as Map<String, dynamic>?;
  String parsedUserName = 'Unknown User';
  String parsedUserPhoneNumber = 'N/A';

  if (userJson != null) {
    final firstName = userJson['first_name'] as String?;
    final lastName = userJson['last_name'] as String?;
    parsedUserPhoneNumber = userJson['phone_number'] as String? ?? 'N/A';

    if (firstName != null && lastName != null) {
      parsedUserName = '$firstName $lastName';
    } else if (firstName != null) {
      parsedUserName = firstName;
    } else if (lastName != null) {
      parsedUserName = lastName;
    }
  }

  // Extract deliverer name from the nested 'Deliverer' object, if available
  String? parsedAssignedDelivererName;
  final delivererJson = json['Deliverer'] as Map<String, dynamic>?;
  if (delivererJson != null) {
    final delivererFirstName = delivererJson['first_name'] as String?;
    final delivererLastName = delivererJson['last_name'] as String?;
    if (delivererFirstName != null && delivererLastName != null) {
      parsedAssignedDelivererName = '$delivererFirstName $delivererLastName';
    } else if (delivererFirstName != null) {
      parsedAssignedDelivererName = delivererFirstName;
    } else if (delivererLastName != null) {
      parsedAssignedDelivererName = delivererLastName;
    }
  }

  return SupplierOrder(
    orderId: order.orderId,
    userId: order.userId,
    supplierId: order.supplierId,
    supplierLocationId: order.supplierLocationId,
    category: order.category,
    details: OrderDetails.fromJson(
      parsedDetails is Map<String, dynamic> ? parsedDetails : {},
      order.category,
    ),
    deliveryAddress: DeliveryAddress.fromJson(
      parsedDeliveryAddress is Map<String, dynamic> 
        ? parsedDeliveryAddress 
        : {},
    ),
    schedule: Schedule.fromJson(
      parsedSchedule is Map<String, dynamic> ? parsedSchedule : {},
    ),
    instructions: order.instructions,
    status: order.status,
    createdAt: order.createdAt,
    estimatedDeliveryTime: order.estimatedDeliveryTime,
    paymentMethod: order.paymentMethod,
    isRecurring: order.isRecurring,
    assignedDelivererId: order.assignedDelivererId,
    userName: parsedUserName,
    userPhoneNumber: parsedUserPhoneNumber,
    assignedDelivererName: parsedAssignedDelivererName,
  );
}

  factory SupplierOrder.fromOrder(Order order, {required String userName, required String userPhoneNumber, String? assignedDelivererName}) {
    return SupplierOrder(
      orderId: order.orderId,
      userId: order.userId,
      supplierId: order.supplierId,
      supplierLocationId: order.supplierLocationId, // Pass supplierLocationId
      category: order.category,
      details: order.details,
      deliveryAddress: order.deliveryAddress,
      schedule: order.schedule,
      instructions: order.instructions,
      status: order.status,
      createdAt: order.createdAt,
      estimatedDeliveryTime: order.estimatedDeliveryTime,
      paymentMethod: order.paymentMethod,
      isRecurring: order.isRecurring,
      assignedDelivererId: order.assignedDelivererId, // Pass assignedDelivererId
      userName: userName,
      userPhoneNumber: userPhoneNumber,
      assignedDelivererName: assignedDelivererName, // Assign deliverer name
    );
  }

  // Method to update order status by supplier
  SupplierOrder updateStatus(String newStatus) {
    return SupplierOrder(
      orderId: orderId,
      userId: userId,
      supplierId: supplierId,
      supplierLocationId: supplierLocationId,
      category: category,
      details: details,
      deliveryAddress: deliveryAddress,
      schedule: schedule,
      instructions: instructions,
      status: newStatus,
      createdAt: createdAt,
      estimatedDeliveryTime: estimatedDeliveryTime,
      paymentMethod: paymentMethod,
      isRecurring: isRecurring,
      assignedDelivererId: assignedDelivererId,
      userName: userName,
      userPhoneNumber: userPhoneNumber,
      assignedDelivererName: assignedDelivererName,
    );
  }

  // Method to add an estimated delivery time
  SupplierOrder setEstimatedDeliveryTime(DateTime? time) {
    return SupplierOrder(
      orderId: orderId,
      userId: userId,
      supplierId: supplierId,
      supplierLocationId: supplierLocationId,
      category: category,
      details: details,
      deliveryAddress: deliveryAddress,
      schedule: schedule,
      instructions: instructions,
      status: status,
      createdAt: createdAt,
      estimatedDeliveryTime: time,
      paymentMethod: paymentMethod,
      isRecurring: isRecurring,
      assignedDelivererId: assignedDelivererId,
      userName: userName,
      userPhoneNumber: userPhoneNumber,
      assignedDelivererName: assignedDelivererName,
    );
  }

  // NEW: Method to assign a deliverer
  SupplierOrder assignDeliverer(String? delivererId, String? delivererName) {
    return SupplierOrder(
      orderId: orderId,
      userId: userId,
      supplierId: supplierId,
      supplierLocationId: supplierLocationId,
      category: category,
      details: details,
      deliveryAddress: deliveryAddress,
      schedule: schedule,
      instructions: instructions,
      status: status,
      createdAt: createdAt,
      estimatedDeliveryTime: estimatedDeliveryTime,
      paymentMethod: paymentMethod,
      isRecurring: isRecurring,
      assignedDelivererId: delivererId,
      userName: userName,
      userPhoneNumber: userPhoneNumber,
      assignedDelivererName: delivererName,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = super.toJson();
    json['user_name'] = userName;
    json['user_phone_number'] = userPhoneNumber;
    if (assignedDelivererName != null) {
      json['assigned_deliverer_name'] = assignedDelivererName;
    }
    return json;
  }
}