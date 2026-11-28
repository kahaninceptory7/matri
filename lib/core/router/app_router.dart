import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/screens/about_you_screen.dart';
import '../../features/onboarding/presentation/screens/conditions_screen.dart';
import '../../features/onboarding/presentation/screens/get_started_screen.dart';
import '../../features/onboarding/presentation/screens/medications_screen.dart';
import '../../features/onboarding/presentation/screens/mobile_number_screen.dart';
import '../../features/onboarding/presentation/screens/otp_screen.dart';
import '../../features/onboarding/presentation/screens/symptoms_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import 'app_routes.dart';

/// One route per onboarding screen, in flow order.
final GoRouter appRouter = createAppRouter();

/// A fresh router with the same routes, used by widget tests.
GoRouter createAppRouter() => GoRouter(
      initialLocation: AppRoutes.welcome,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.welcome,
          builder: (_, __) => const WelcomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.getStarted,
          builder: (_, __) => const GetStartedScreen(),
        ),
        GoRoute(
          path: AppRoutes.mobileNumber,
          builder: (_, __) => const MobileNumberScreen(),
        ),
        GoRoute(
          path: AppRoutes.otp,
          builder: (_, __) => const OtpScreen(),
        ),
        GoRoute(
          path: AppRoutes.aboutYou,
          builder: (_, __) => const AboutYouScreen(),
        ),
        GoRoute(
          path: AppRoutes.symptoms,
          builder: (_, __) => const SymptomsScreen(),
        ),
        GoRoute(
          path: AppRoutes.medications,
          builder: (_, __) => const MedicationsScreen(),
        ),
        GoRoute(
          path: AppRoutes.conditions,
          builder: (_, __) => const ConditionsScreen(),
        ),
      ],
    );
