class ReviewModel {
  final String id;
  final String serviceRequestId;
  final String clientId;
  final String workerId;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.serviceRequestId,
    required this.clientId,
    required this.workerId,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ReviewModel(
      id: documentId,
      serviceRequestId: data['serviceRequestId'] ?? '',
      clientId: data['clientId'] ?? '',
      workerId: data['workerId'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      comment: data['comment'] ?? '',
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceRequestId': serviceRequestId,
      'clientId': clientId,
      'workerId': workerId,
      'rating': rating,
      'comment': comment,
      'createdAt': createdAt,
    };
  }
}