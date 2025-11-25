import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';
import '../../core/providers/firebase_providers.dart';
import '../client_dashboard/screens/client_dashboard_screen.dart';
import '../boss_dashboard/screens/boss_dashboard_screen.dart';
import '../worker_dashboard/screens/worker_dashboard_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authService = ref.watch(authServiceProvider);
    final authState = ref.watch(authStateChangesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () async {
              await authService.signOut();
              // La redirection est gérée par le routeur
            },
          )
        ],
      ),
      body: authState.when(
        data: (user) {
          if (user == null) {
            // Ceci ne devrait pas arriver grâce au routeur, mais c'est une sécurité
            return const Center(child: Text('Veuillez vous connecter.'));
          }

          final userModelProvider = ref.watch(userProvider(user.uid));

          return userModelProvider.when(
            data: (userModel) {
              if (userModel == null) {
                // User document not yet created, show loading
                return const Center(child: CircularProgressIndicator());
              }
              // Redirige directement vers le bon tableau de bord en fonction du rôle
              switch (userModel.role) {
                case UserRole.client:
                  return const ClientDashboardScreen();
                case UserRole.ouvrier:
                  return const WorkerDashboardScreen();
                case UserRole.patron:
                  return const BossDashboardScreen();
                default:
                  return const Center(child: Text('Rôle non défini.'));
              }
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Center(
              child: Text('Impossible de charger les données utilisateur: $error'),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text("Une erreur d'authentification est survenue: $error"),
        ),
      ),
    );
  }
}
