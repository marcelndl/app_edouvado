import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/firebase_providers.dart';

class MyApplicationsScreen extends ConsumerWidget {
  const MyApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateChangesProvider).value;

    if (user == null) {
      // Should not happen due to router redirects
      return const Scaffold(body: Center(child: Text('Veuillez vous connecter.')));
    }

    final applicationsProvider = ref.watch(workerApplicationsProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Candidatures'),
      ),
      body: applicationsProvider.when(
        data: (applications) {
          if (applications.isEmpty) {
            return const Center(child: Text('Vous n\'avez postulé à aucune offre.'));
          }
          return ListView.builder(
            itemCount: applications.length,
            itemBuilder: (context, index) {
              final application = applications[index];
              final requestProvider = ref.watch(serviceRequestProvider(application.serviceRequestId));
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                child: requestProvider.when(
                  data: (request) {
                    return ListTile(
                      title: Text(request.title),
                      subtitle: Text(request.category),
                      trailing: Chip(
                        label: Text(application.status.toString().split('.').last),
                      ),
                    );
                  },
                  loading: () => const ListTile(title: Text('Chargement de la mission...')),
                  error: (error, stack) => ListTile(title: Text('Erreur: $error')),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Erreur: $error')),
      ),
    );
  }
}
