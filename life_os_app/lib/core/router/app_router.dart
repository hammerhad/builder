import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/data/repositories/repositories.dart';
import '../../features/auth/presentation/screens/auth_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/habits/presentation/screens/habits_screen.dart';
import '../../features/habits/presentation/screens/habit_detail_screen.dart';
import '../../features/habits/presentation/screens/create_habit_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/tasks/presentation/screens/create_task_screen.dart';
import '../../features/gym/presentation/screens/gym_screen.dart';
import '../../features/gym/presentation/screens/workout_session_screen.dart';
import '../../features/gym/presentation/screens/create_template_screen.dart';
import '../../features/business/presentation/screens/business_screen.dart';
import '../../features/journal/presentation/screens/journal_screen.dart';
import '../../features/mood/presentation/screens/mood_checkin_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/subscription/presentation/screens/paywall_screen.dart';
import '../animations/page_transitions.dart';
import 'shell_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isOnAuthRoute = state.matchedLocation == '/auth';
      final isOnSplash = state.matchedLocation == '/';
      final isOnOnboarding = state.matchedLocation == '/onboarding';

      // If not logged in and not on auth/splash, redirect to auth
      if (!isLoggedIn && !isOnAuthRoute && !isOnSplash) {
        return '/auth';
      }

      // If logged in and on auth route, redirect to dashboard
      if (isLoggedIn && isOnAuthRoute) {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => FadeThroughPage(
          key: state.pageKey,
          child: const SplashScreen(),
        ),
      ),

      // Auth
      GoRoute(
        path: '/auth',
        pageBuilder: (context, state) => FadeThroughPage(
          key: state.pageKey,
          child: const AuthScreen(),
        ),
      ),

      // Onboarding
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => SlideUpPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),

      // Shell with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        pageBuilder: (context, state, child) => FadeThroughPage(
          key: state.pageKey,
          child: ShellScreen(child: child),
        ),
        routes: [
          // Dashboard
          GoRoute(
            path: '/dashboard',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const DashboardScreen(),
            ),
          ),

          // Habits
          GoRoute(
            path: '/habits',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const HabitsScreen(),
            ),
            routes: [
              GoRoute(
                path: 'create',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => SlideUpPage(
                  key: state.pageKey,
                  child: const CreateHabitScreen(),
                ),
              ),
              GoRoute(
                path: ':habitId',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => SharedAxisPage(
                  key: state.pageKey,
                  child: HabitDetailScreen(
                    habitId: state.pathParameters['habitId']!,
                  ),
                ),
              ),
            ],
          ),

          // Tasks
          GoRoute(
            path: '/tasks',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const TasksScreen(),
            ),
            routes: [
              GoRoute(
                path: 'create',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => SlideUpPage(
                  key: state.pageKey,
                  child: const CreateTaskScreen(),
                ),
              ),
            ],
          ),

          // Gym
          GoRoute(
            path: '/gym',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const GymScreen(),
            ),
            routes: [
              GoRoute(
                path: 'session/:sessionId',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => SlideUpPage(
                  key: state.pageKey,
                  child: WorkoutSessionScreen(
                    sessionId: state.pathParameters['sessionId']!,
                  ),
                ),
              ),
              GoRoute(
                path: 'template/create',
                parentNavigatorKey: _rootNavigatorKey,
                pageBuilder: (context, state) => SlideUpPage(
                  key: state.pageKey,
                  child: const CreateTemplateScreen(),
                ),
              ),
            ],
          ),

          // Business
          GoRoute(
            path: '/business',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const BusinessScreen(),
            ),
          ),

          // Journal
          GoRoute(
            path: '/journal',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const JournalScreen(),
            ),
          ),

          // Analytics
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const AnalyticsScreen(),
            ),
          ),

          // Settings
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => FadeThroughPage(
              key: state.pageKey,
              child: const SettingsScreen(),
            ),
          ),
        ],
      ),

      // Mood Check-in (modal)
      GoRoute(
        path: '/mood-checkin',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => SlideUpPage(
          key: state.pageKey,
          child: const MoodCheckinScreen(),
        ),
      ),

      // Paywall (modal)
      GoRoute(
        path: '/paywall',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => SlideUpPage(
          key: state.pageKey,
          child: PaywallScreen(
            feature: state.uri.queryParameters['feature'],
          ),
        ),
      ),
    ],
    errorPageBuilder: (context, state) => FadeThroughPage(
      key: state.pageKey,
      child: _ErrorScreen(error: state.error),
    ),
  );
});

class _ErrorScreen extends StatelessWidget {
  final GoException? error;

  const _ErrorScreen({this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text('Page not found'),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
