import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentStatus { enAttente, reussi, echoue }

class PaymentModel {
  final String id;
  final String serviceRequestId;
  final double amount;
  final String currency;
  final String fromClientId;
  final String toWorkerId;
  final PaymentStatus status;
  final String? paymentIntentId;
  final DateTime createdAt;

  PaymentModel({
    required this.id,
    required this.serviceRequestId,
    required this.amount,
    required this.currency,
    required this.fromClientId,
    required this.toWorkerId,
    required this.status,
    this.paymentIntentId,
    required this.createdAt,
  });

  factory PaymentModel.fromMap(Map<String, dynamic> data, String documentId) {
    return PaymentModel(
      id: documentId,
      serviceRequestId: data['serviceRequestId'],
      amount: (data['amount'] as num).toDouble(),
      currency: data['currency'],
      fromClientId: data['fromClientId'],
      toWorkerId: data['toWorkerId'],
      status: PaymentStatus.values.firstWhere((e) => e.toString() == 'PaymentStatus.${data['status']}'),
      paymentIntentId: data['paymentIntentId'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceRequestId': serviceRequestId,
      'amount': amount,
      'currency': currency,
      'fromClientId': fromClientId,
      'toWorkerId': toWorkerId,
      'status': status.toString().split('.').last,
      'paymentIntentId': paymentIntentId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
