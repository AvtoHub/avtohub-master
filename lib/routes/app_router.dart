import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/auth_provider.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/onboarding/screens/onboarding_screen.dart';
import '../features/auth/screens/awaiting_verification_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/requests/screens/requests_screen.dart';
import '../features/active_job/screens/active_job_screen.dart';
import '../features/history/screens/history_screen.dart';
import '../features/history/screens/job_detail_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/earnings/screens/earnings_screen.dart';
import '../features/chat/screens/chat_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/reviews/screens/reviews_screen.dart';
import '../features/support/screens/support_screen.dart';
import '../shared/widgets/main_scaffold.dart';

// Route names
class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String onboarding = '/onboarding';
  static const String awaitingVerification = '/awaiting-verification';
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String requests = '/requests';
  static const String activeJob = '/active-job';
  static const String history = '/history';
  static const String jobDetail = '/history/:id';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String earnings = '/earnings';
  static const String chat = '/chat/:chatId';
  static const String notifications = '/notifications';
  static const String support = '/support';
  static const String reviews = '/reviews';
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final profileState = ref.watch(providerProfileProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoading = authState.isLoading || profileState.isLoading;

      if (isLoading) return null;

      final isOnAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register ||
          state.matchedLocation == AppRoutes.forgotPassword;

      if (!isLoggedIn) {
        if (!isOnAuthRoute) return AppRoutes.login;
        return null;
      }

      final profile = profileState.valueOrNull;

      // No profile yet → onboarding
      if (profile == null && !isOnAuthRoute) {
        if (state.matchedLocation != AppRoutes.onboarding) {
          return AppRoutes.onboarding;
        }
        return null;
      }

      // Profile exists but not verified → awaiting verification
      if (profile != null && !profile.isVerified) {
        if (state.matchedLocation != AppRoutes.awaitingVerification) {
          return AppRoutes.awaitingVerification;
        }
        return null;
      }

      // Logged in, verified, on auth route → redirect to home
      if (isOnAuthRoute) return AppRoutes.home;

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.awaitingVerification,
        builder: (_, __) => const AwaitingVerificationScreen(),
      ),

      // Main shell with bottom nav
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            redirect: (_, __) => AppRoutes.dashboard,
          ),
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.requests,
            builder: (_, __) => const RequestsScreen(),
          ),
          GoRoute(
            path: AppRoutes.history,
            builder: (_, __) => const HistoryScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => JobDetailScreen(
                  jobId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.earnings,
            builder: (_, __) => const EarningsScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),

      // Full-screen routes (no bottom nav)
      GoRoute(
        path: AppRoutes.activeJob,
        builder: (_, __) => const ActiveJobScreen(),
      ),
      GoRoute(
        path: '/chat/:chatId',
        builder: (context, state) => ChatScreen(
          chatId: state.pathParameters['chatId']!,
          requestId: state.uri.queryParameters['requestId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.support,
        builder: (_, __) => const SupportScreen(),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.reviews,
        builder: (_, __) => const ReviewsScreen(),
      ),
    ],
  );
});
