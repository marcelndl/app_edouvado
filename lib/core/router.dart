
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:edouavodo/features/auth/screens/auth_wrapper_screen.dart'; // New import

import '../features/auth/screens/splash_screen.dart';
import '../features/home/home_screen.dart';
import '../features/client_dashboard/screens/client_dashboard_screen.dart';
import '../features/client_dashboard/screens/add_service_request_screen.dart';
import '../features/client_dashboard/screens/client_service_request_details_screen.dart';
import '../features/client_dashboard/screens/review_worker_screen.dart';
import '../features/worker_dashboard/screens/worker_dashboard_screen.dart';
import '../features/worker_dashboard/screens/my_applications_screen.dart';
import '../features/boss_dashboard/screens/boss_dashboard_screen.dart';
import '../features/boss_dashboard/screens/service_request_details_screen.dart';
import 'providers/firebase_providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateChangesProvider);

  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthWrapperScreen(initialLocation: '/login'),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const AuthWrapperScreen(initialLocation: '/signup'),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/client/dashboard',
        builder: (context, state) => const ClientDashboardScreen(),
      ),
      GoRoute(
        path: '/client/add-request',
        builder: (context, state) => const AddServiceRequestScreen(),
      ),
      GoRoute(
        path: '/client/request/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ClientServiceRequestDetailsScreen(serviceRequestId: id);
        },
      ),
      GoRoute(
        path: '/client/review/:serviceRequestId/:assignedWorkerId/:clientId',
        builder: (context, state) {
          final serviceRequestId = state.pathParameters['serviceRequestId']!;
          final assignedWorkerId = state.pathParameters['assignedWorkerId']!;
          final clientId = state.pathParameters['clientId']!;
          return ReviewWorkerScreen(
            serviceRequestId: serviceRequestId,
            assignedWorkerId: assignedWorkerId,
            clientId: clientId,
          );
        },
      ),
      GoRoute(
        path: '/worker/dashboard',
        builder: (context, state) => const WorkerDashboardScreen(),
      ),
      GoRoute(
        path: '/worker/applications',
        builder: (context, state) => const MyApplicationsScreen(),
      ),
      GoRoute(
        path: '/boss/dashboard',
        builder: (context, state) => const BossDashboardScreen(),
      ),
      GoRoute(
        path: '/boss/request/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ServiceRequestDetailsScreen(serviceRequestId: id);
        },
      ),
    ],
    redirect: (context, state) {
      // While waiting for auth state, show splash
      if (authState.isLoading || authState.hasError) {
        return '/splash';
      }

      final user = authState.value;

      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/signup';

      // User is not logged in
      if (user == null) {
        // Redirect to /login if not already on an auth route.
        return isAuthRoute ? null : '/login';
      }

      // User is logged in
      // Redirect to /home if they are on an auth route.
      if (isAuthRoute || state.matchedLocation == '/splash') {
        return '/home';
      }

      // No redirect needed.
      return null;
    },
  );
});
