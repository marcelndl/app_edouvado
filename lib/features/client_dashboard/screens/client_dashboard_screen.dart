import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/firebase_providers.dart';

// Helper class to map ServiceRequestStatus to UI properties
class _StatusUI {
  final String text;
  final Color color;
  const _StatusUI(this.text, this.color);
}

class ClientDashboardScreen extends ConsumerWidget {
  const ClientDashboardScreen({super.key});

  // Maps the enum from the data model to UI properties
  _StatusUI _mapStatusToUI(ServiceRequestStatus status) {
    switch (status) {
      case ServiceRequestStatus.ouverte:
        return const _StatusUI('En attente', Colors.orange);
      case ServiceRequestStatus.assignee:
        return const _StatusUI('Assignée', Colors.blue);
      case ServiceRequestStatus.enCours:
        return _StatusUI('En cours', Colors.blue.shade700);
      case ServiceRequestStatus.terminee:
        return const _StatusUI('Terminée', Colors.green);
      case ServiceRequestStatus.annulee:
        return const _StatusUI('Annulée', Colors.red);
      
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);
    final user = authState.value;

    // Watch the user data provider if the user is logged in
    final userDataProvider = user != null ? ref.watch(userProvider(user.uid)) : null;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6A1B9A), Color(0xFF303F9F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(userDataProvider),
                const SizedBox(height: 32),
                _buildNewRequestButton(context),
                const SizedBox(height: 32),
                _buildPastRequestsSection(user?.uid, ref),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<UserModel?>? userDataProvider) {
    // Determine the welcome message based on the provider state
    final welcomeMessage = userDataProvider?.when(
          data: (userModel) => userModel != null ? 'Bienvenue ${userModel.displayName}' : 'Bienvenue Client',
          loading: () => 'Chargement...',
          error: (err, stack) => 'Erreur',
        ) ?? 'Bienvenue Client';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tableau de bord',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          welcomeMessage,
          style: TextStyle(
            color: Colors.white.withAlpha(230),
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildNewRequestButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => context.go('/client/add-request'),
      icon: const Icon(Icons.add, color: Colors.white),
      label: const Text(
        'Faire une demande',
        style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade700,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        elevation: 5,
      ),
    );
  }

  Widget _buildPastRequestsSection(String? userId, WidgetRef ref) {
    if (userId == null) {
      return const Center(child: Text('Veuillez vous connecter.', style: TextStyle(color: Colors.white)));
    }

    final requestsAsync = ref.watch(clientServiceRequestsProvider(userId));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Demandes déjà faites',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        requestsAsync.when(
          data: (requests) {
            if (requests.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Vous n\'avez fait aucune demande.', style: TextStyle(color: Colors.white70)),
                ),
              );
            }
            return ListView.separated(
              itemCount: requests.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final request = requests[index];
                return _buildRequestCard(context, request);
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Erreur: ${err.toString()}', style: const TextStyle(color: Colors.white))),
        ),
      ],
    );
  }

  Widget _buildRequestCard(BuildContext context, ServiceRequestModel request) {
    final statusUI = _mapStatusToUI(request.status);

    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: statusUI.color.withAlpha(38),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      statusUI.text,
                      style: TextStyle(
                        color: statusUI.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () => context.go('/client/request/${request.id}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[200],
                foregroundColor: Colors.black87,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text('Voir'),
            ),
          ],
        ),
      ),
    );
  }
}