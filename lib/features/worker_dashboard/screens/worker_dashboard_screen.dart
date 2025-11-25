import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/firebase_providers.dart';

class WorkerDashboardScreen extends ConsumerWidget {
  const WorkerDashboardScreen({super.key});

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
            colors: [Color(0xFF4A148C), Color(0xFF3F51B5)], // Violet/Blue gradient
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
                _buildAvailableRequestsSection(ref),
                const SizedBox(height: 32),
                _buildAssignedMissionsSection(user?.uid, ref),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AsyncValue<UserModel?>? userDataProvider) {
    final welcomeMessage = userDataProvider?.when(
          data: (userModel) => userModel != null ? 'Bienvenue ${userModel.displayName}' : 'Bienvenue Ouvrier',
          loading: () => 'Chargement...',
          error: (err, stack) => 'Erreur',
        ) ?? 'Bienvenue Ouvrier';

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

  Widget _buildAvailableRequestsSection(WidgetRef ref) {
    final requestsAsync = ref.watch(openServiceRequestsProvider);
    return _buildSection(
      title: 'Demandes disponibles',
      asyncValue: requestsAsync,
      itemBuilder: (context, request) => _buildAvailableRequestCard(request),
      emptyMessage: 'Aucune demande disponible pour le moment.',
    );
  }

  Widget _buildAssignedMissionsSection(String? userId, WidgetRef ref) {
    if (userId == null) return const SizedBox.shrink(); // Or a login prompt
    final missionsAsync = ref.watch(assignedMissionsProvider(userId));
    return _buildSection(
      title: 'Missions assignées',
      asyncValue: missionsAsync,
      itemBuilder: (context, mission) => _buildAssignedMissionCard(mission),
      emptyMessage: 'Vous n\'avez aucune mission assignée.',
    );
  }

  Widget _buildSection({
    required String title,
    required AsyncValue<List<ServiceRequestModel>> asyncValue,
    required Widget Function(BuildContext, ServiceRequestModel) itemBuilder,
    required String emptyMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        asyncValue.when(
          data: (requests) {
            if (requests.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(emptyMessage, style: const TextStyle(color: Colors.white70)),
                ),
              );
            }
            return ListView.separated(
              itemCount: requests.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => itemBuilder(context, requests[index]),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Erreur: ${err.toString()}', style: const TextStyle(color: Colors.white))),
        ),
      ],
    );
  }

  Widget _buildAvailableRequestCard(ServiceRequestModel request) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(request.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(request.description, style: TextStyle(color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: () { /* Handle apply action */ },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
                ),
                child: const Text('Postuler'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssignedMissionCard(ServiceRequestModel mission) {
    final statusMap = {
      ServiceRequestStatus.enCours: const Color.fromARGB(255, 2, 103, 185),
      ServiceRequestStatus.terminee: Colors.green,
      ServiceRequestStatus.assignee: Colors.blue,
    };
    final statusText = mission.status.toString().split('.').last.replaceAll('_', ' ');

    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(mission.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
              decoration: BoxDecoration(
                color: (statusMap[mission.status] ?? Colors.grey).withAlpha(38),
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusMap[mission.status] ?? Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}