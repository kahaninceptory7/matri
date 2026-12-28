import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/screens/about_you_screen.dart';
import '../../features/onboarding/presentation/screens/login_register_screen.dart';
import '../../features/onboarding/presentation/screens/mobile_number_screen.dart';
import '../../features/onboarding/presentation/screens/otp_screen.dart';
import '../../features/onboarding/presentation/screens/period_pain_screen.dart';
import '../../features/onboarding/presentation/screens/question_one_screen.dart';
import '../../features/onboarding/presentation/screens/question_three_screen.dart';
import '../../features/onboarding/presentation/screens/question_two_screen.dart';
import '../../features/onboarding/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import 'app_routes.dart';
import 'app_slide_page.dart';
import 'onboarding_route_observer.dart';

/// One route per onboarding screen, in flow order.
final GoRouter appRouter = createAppRouter();

/// A fresh router with the same routes, used by widget tests.
GoRouter createAppRouter() => GoRouter(
      initialLocation: AppRoutes.splash,
      observers: <NavigatorObserver>[OnboardingRouteObserver()],
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (_, state) => _slidePage(state, const SplashScreen()),
        ),
        GoRoute(
          path: AppRoutes.welcome,
          pageBuilder: (_, state) => _slidePage(state, const WelcomeScreen()),
        ),
        GoRoute(
          path: AppRoutes.loginRegister,
          pageBuilder: (_, state) =>
              _slidePage(state, const LoginRegisterScreen()),
        ),
        GoRoute(
          path: AppRoutes.mobileNumber,
          pageBuilder: (_, state) =>
              _slidePage(state, const MobileNumberScreen()),
        ),
        GoRoute(
          path: AppRoutes.otp,
          pageBuilder: (_, state) => _slidePage(state, const OtpScreen()),
        ),
        GoRoute(
          path: AppRoutes.aboutYou,
          pageBuilder: (_, state) => _slidePage(state, const AboutYouScreen()),
        ),
        GoRoute(
          path: AppRoutes.periodPain,
          pageBuilder: (_, state) =>
              _slidePage(state, const PeriodPainScreen()),
        ),
        GoRoute(
          path: AppRoutes.questionOne,
          pageBuilder: (_, state) =>
              _slidePage(state, const QuestionOneScreen()),
        ),
        GoRoute(
          path: AppRoutes.questionTwo,
          pageBuilder: (_, state) =>
              _slidePage(state, const QuestionTwoScreen()),
        ),
        GoRoute(
          path: AppRoutes.questionThree,
          pageBuilder: (_, state) =>
              _slidePage(state, const QuestionThreeScreen()),
        ),
      ],
    );

Page<void> _slidePage(GoRouterState state, Widget child) => AppSlidePage<void>(
      key: state.pageKey,
      name: state.uri.path,
      child: child,
    );
