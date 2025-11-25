class ApplicationModel {
  final String id;
  final String serviceRequestId;
  final String workerId;
  final String status; // e.g., 'pending', 'approved', 'rejected'
  final DateTime appliedAt;

  ApplicationModel({
    required this.id,
    required this.serviceRequestId,
    required this.workerId,
    required this.status,
    required this.appliedAt,
  });

  factory ApplicationModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ApplicationModel(
      id: documentId,
      serviceRequestId: data['serviceRequestId'] ?? '',
      workerId: data['workerId'] ?? '',
      status: data['status'] ?? 'pending',
      appliedAt: data['appliedAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'serviceRequestId': serviceRequestId,
      'workerId': workerId,
      'status': status,
      'appliedAt': appliedAt,
    };
  }
}
