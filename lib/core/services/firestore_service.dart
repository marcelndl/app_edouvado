import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edouavodo/core/models/models.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<UserModel?> streamUser(String uid) {
    return _db.collection('utilisateurs').doc(uid).snapshots().map((snap) {
      if (snap.exists) {
        return UserModel.fromMap(snap.data()!, snap.id);
      } else {
        return null;
      }
    });
  }

  Stream<List<ServiceRequestModel>> streamServiceRequestsByStatus(String status) {
    return _db
        .collection('demandes')
        .where('statut', isEqualTo: status)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ServiceRequestModel>> streamServiceRequestsByWorker(String workerId) {
    return _db
        .collection('demandes')
        .where('idOuvrier', isEqualTo: workerId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
            .toList());
  }
  
  Stream<List<ServiceRequestModel>> streamClientServiceRequests(String clientId) {
    return _db
        .collection('demandes')
        .where('idClient', isEqualTo: clientId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ServiceRequestModel>> streamOpenServiceRequests() {
    return _db
        .collection('demandes')
        .where('statut', isEqualTo: 'ouverte')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ServiceRequestModel>> streamServiceRequests() {
     return _db
        .collection('demandes')
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ServiceRequestModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<List<ApplicationModel>> streamApplicationsForRequest(String serviceRequestId) {
    return _db
        .collection('applications')
        .where('serviceRequestId', isEqualTo: serviceRequestId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ApplicationModel.fromMap(doc.data(), doc.id))
            .toList());
  }
  
  Stream<List<ApplicationModel>> streamWorkerApplications(String workerId) {
    return _db
        .collection('applications')
        .where('workerId', isEqualTo: workerId)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ApplicationModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  Stream<ServiceRequestModel> streamServiceRequest(String serviceRequestId) {
    return _db
        .collection('demandes')
        .doc(serviceRequestId)
        .snapshots()
        .map((snap) => ServiceRequestModel.fromMap(snap.data()!, snap.id));
  }

  Future<void> addServiceRequest(ServiceRequestModel request) {
    return _db.collection('demandes').add(request.toMap());
  }

  Future<void> addReview(ReviewModel review) {
    return _db.collection('evaluations').add(review.toMap());
  }

  Future<void> assignWorkerToRequest(String serviceRequestId, String workerId) {
    return _db.collection('demandes').doc(serviceRequestId).update({
      'idOuvrier': workerId,
      'statut': 'assignee',
    });
  }

  Future<void> setUser(UserModel user) {
    return _db.collection('utilisateurs').doc(user.uid).set(user.toMap());
  }
}