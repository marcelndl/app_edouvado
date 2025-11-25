import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edouavodo/core/providers/firebase_providers.dart';


class ClientServiceRequestDetailsScreen extends ConsumerWidget {
  final String serviceRequestId;

  const ClientServiceRequestDetailsScreen({super.key, required this.serviceRequestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsyncValue = ref.watch(serviceRequestProvider(serviceRequestId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la Demande'),
      ),
      body: requestAsyncValue.when(
        data: (request) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                _buildDetailRow('Titre', request.title),
                _buildDetailRow('Catégorie', request.category),
                _buildDetailRow('Adresse', request.address),
                _buildDetailRow('Statut', request.status.toString().split('.').last),
                _buildDetailRow('Description', request.description, maxLines: null),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Erreur: $err')),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {int? maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18),
            maxLines: maxLines,
            overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
