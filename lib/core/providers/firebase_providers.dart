import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

final pendingRequestsProvider = StreamProvider<List<ServiceRequestModel>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamServiceRequestsByStatus('ouverte');
});

final assignedMissionsProvider = StreamProvider.family<List<ServiceRequestModel>, String>((ref, workerId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamServiceRequestsByWorker(workerId);
});

// Provider for AuthService
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

// Provider for FirestoreService
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

// Provider for Auth State Changes
final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// Provider for User Data
final userProvider = StreamProvider.family<UserModel?, String>((ref, uid) {
  return ref.watch(firestoreServiceProvider).streamUser(uid);
});

// Provider for Client's Service Requests
final clientServiceRequestsProvider = StreamProvider.family<List<ServiceRequestModel>, String>((ref, clientId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamClientServiceRequests(clientId);
});

// Provider for Open Service Requests
final openServiceRequestsProvider = StreamProvider<List<ServiceRequestModel>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamOpenServiceRequests();
});

// Provider for All Service Requests
final allServiceRequestsProvider = StreamProvider<List<ServiceRequestModel>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamServiceRequests();
});

// Provider for Applications for a specific Service Request
final applicationsForRequestProvider = StreamProvider.family<List<ApplicationModel>, String>((ref, serviceRequestId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamApplicationsForRequest(serviceRequestId);
});

// Provider for a worker's applications
final workerApplicationsProvider = StreamProvider.family<List<ApplicationModel>, String>((ref, workerId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamWorkerApplications(workerId);
});

// Provider for a single service request
final serviceRequestProvider = StreamProvider.family<ServiceRequestModel, String>((ref, serviceRequestId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.streamServiceRequest(serviceRequestId);
});
