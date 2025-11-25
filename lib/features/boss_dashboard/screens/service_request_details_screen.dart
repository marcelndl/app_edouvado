import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/firebase_providers.dart';

class ServiceRequestDetailsScreen extends ConsumerWidget {
  final String serviceRequestId;
  const ServiceRequestDetailsScreen({super.key, required this.serviceRequestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(serviceRequestProvider(serviceRequestId));
    final applicationsAsync = ref.watch(applicationsForRequestProvider(serviceRequestId));
    final bossId = ref.watch(authStateChangesProvider).value?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la Mission'),
      ),
      body: requestAsync.when(
        data: (request) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Titre', request.title),
              _buildDetailRow('Catégorie', request.category),
              _buildDetailRow('Adresse', request.address),
              const SizedBox(height: 24),
              if (bossId != null)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await ref.read(firestoreServiceProvider).assignWorkerToRequest(serviceRequestId, bossId);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mission acceptée!')),
                      );
                      context.go('/boss/dashboard');
                    },
                    icon: const Icon(Icons.person_add_alt_1),
                    label: const Text('Accepter la mission moi-même'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16.0)),
                  ),
                ),
              const Divider(height: 40, thickness: 1),
              const Text(
                'Candidats',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: applicationsAsync.when(
                  data: (applications) {
                    if (applications.isEmpty) {
                      return const Center(child: Text('Aucun candidat pour le moment.'));
                    }
                    return ListView.builder(
                      itemCount: applications.length,
                      itemBuilder: (context, index) {
                        final application = applications[index];
                        final workerDataProvider = ref.watch(userProvider(application.workerId));
                        return workerDataProvider.when(
                          data: (worker) {
                            if (worker == null) {
                              return const ListTile(title: Text('Profil introuvable.'));
                            }
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 4.0),
                              child: ListTile(
                                title: Text(worker.displayName),
                                subtitle: Text(worker.email),
                                trailing: ElevatedButton(
                                  onPressed: () async {
                                    await ref.read(firestoreServiceProvider).assignWorkerToRequest(serviceRequestId, worker.uid);
                                    if (!context.mounted) return;
                                    context.go('/boss/dashboard');
                                  },
                                  child: const Text('Assigner'),
                                ),
                              ),
                            );
                          },
                          loading: () => const ListTile(title: Text('Chargement du profil...')),
                          error: (error, stack) => ListTile(title: Text('Erreur: $error')),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(child: Text('Erreur: $error')),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Erreur: $error')),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
