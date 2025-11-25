import 'package:cloud_firestore/cloud_firestore.dart';

enum ServiceRequestStatus {
  ouverte,
  assignee,
  enCours,
  terminee,
  annulee,
}

class ServiceRequestModel {
  final String id;
  final String clientId;
  final String? patronId;
  final String? ouvrierId;
  final String title;
  final String description;
  final ServiceRequestStatus status;
  final String category;
  final String address;
  final GeoPoint location;
  final DateTime createdAt;

  ServiceRequestModel({
    required this.id,
    required this.clientId,
    this.patronId,
    this.ouvrierId,
    required this.title,
    required this.description,
    required this.status,
    required this.category,
    required this.address,
    required this.location,
    required this.createdAt,
  });

  factory ServiceRequestModel.fromMap(Map<String, dynamic> data, String documentId) {
    return ServiceRequestModel(
      id: documentId,
      clientId: data['idClient'] ?? '',
      patronId: data['idPatron'],
      ouvrierId: data['idOuvrier'],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      status: ServiceRequestStatus.values.firstWhere((e) => e.toString() == 'ServiceRequestStatus.${data['statut']}', orElse: () => ServiceRequestStatus.ouverte),
      category: data['category'] ?? '',
      address: data['address'] ?? '',
      location: data['location'] ?? const GeoPoint(0,0),
      createdAt: data['createdAt']?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idClient': clientId,
      'idPatron': patronId,
      'idOuvrier': ouvrierId,
      'title': title,
      'description': description,
      'statut': status.toString().split('.').last,
      'category': category,
      'address': address,
      'location': location,
      'createdAt': createdAt,
    };
  }
}