
import '../../../core/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/firebase_providers.dart'; // Provider to get user info

class BossDashboardScreen extends ConsumerWidget {
  const BossDashboardScreen({super.key});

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
              children: [
                _buildHeader(userDataProvider),
                const SizedBox(height: 24),
                _buildRequestsList(context, ref),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to the page for creating a new request
          // context.go('/boss/add-request');
        },
        backgroundColor: Colors.deepPurpleAccent,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<UserModel?>? userDataProvider) {
    final welcomeMessage = userDataProvider?.when(
          data: (userModel) => userModel != null ? 'Bienvenue ${userModel.displayName}' : 'Bienvenue Patron',
          loading: () => 'Chargement...',
          error: (err, stack) => 'Erreur',
        ) ?? 'Bienvenue Patron';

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

  Widget _buildRequestsList(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(allServiceRequestsProvider);

    return Card(
      elevation: 8.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Toutes les Demandes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            requestsAsync.when(
              data: (requests) {
                // Filter and sort requests
                final filteredRequests = requests.where((r) => 
                  r.status == ServiceRequestStatus.ouverte || 
                  r.status == ServiceRequestStatus.assignee || 
                  r.status == ServiceRequestStatus.enCours
                ).toList();

                filteredRequests.sort((a, b) {
                  if (a.status == ServiceRequestStatus.ouverte && b.status != ServiceRequestStatus.ouverte) return -1;
                  if (a.status != ServiceRequestStatus.ouverte && b.status == ServiceRequestStatus.ouverte) return 1;
                  return b.createdAt.compareTo(a.createdAt); // Sort by date otherwise
                });

                if (filteredRequests.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('Aucune demande active pour le moment.'),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredRequests.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final request = filteredRequests[index];
                    return _buildRequestItem(context, request);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(
                child: Text("Erreur: ${err.toString()}")
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestItem(BuildContext context, ServiceRequestModel request) {
    final bool isOpen = request.status == ServiceRequestStatus.ouverte;
    final statusText = isOpen ? 'En attente' : 'En cours';
    final statusColor = isOpen ? Colors.orange : Colors.blue;

    return Opacity(
      opacity: isOpen ? 1.0 : 0.6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: Colors.grey[200]!)
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            isOpen
              ? ElevatedButton(
                  onPressed: () {
                    context.go('/boss/request/${request.id}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: const Text('Voir'),
                )
              : const Chip(
                  label: Text('En cours', style: TextStyle(color: Colors.white)),
                  backgroundColor: Colors.grey,
                ),
          ],
        ),
      ),
    );
  }
}
