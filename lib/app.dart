import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:boarding_house_finder/core/constants/app_constants.dart';
import 'package:boarding_house_finder/core/theme/app_spacing.dart';
import 'package:boarding_house_finder/core/theme/app_theme.dart';
import 'package:boarding_house_finder/features/assistant/view_models/assistant_view_model.dart';
import 'package:boarding_house_finder/features/auth/view_models/auth_view_model.dart';
import 'package:boarding_house_finder/features/auth/views/sign_in_screen.dart';
import 'package:boarding_house_finder/features/favorites/view_models/favorites_view_model.dart';
import 'package:boarding_house_finder/features/listings/view_models/listings_view_model.dart';
import 'package:boarding_house_finder/features/map/view_models/map_view_model.dart';
import 'package:boarding_house_finder/features/onboarding/views/onboarding_screen.dart';
import 'package:boarding_house_finder/features/onboarding/views/splash_screen.dart';
import 'package:boarding_house_finder/shared/widgets/main_navigation_shell.dart';

enum _AppStage { splash, onboarding, signIn, main }

class BoardingHouseFinderApp extends StatelessWidget {
  const BoardingHouseFinderApp({
    super.key,
    this.splashDuration = const Duration(milliseconds: 1100),
  });

  final Duration splashDuration;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(),
        ),
        ChangeNotifierProvider<ListingsViewModel>(
          create: (_) => ListingsViewModel(),
        ),
        ChangeNotifierProvider<MapViewModel>(
          create: (_) => MapViewModel(),
        ),
        ChangeNotifierProvider<FavoritesViewModel>(
          create: (_) => FavoritesViewModel(),
        ),
        ChangeNotifierProvider<AssistantViewModel>(
          create: (_) => AssistantViewModel(),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: _StayFinderRootFlow(splashDuration: splashDuration),
      ),
    );
  }
}

class _StayFinderRootFlow extends StatefulWidget {
  const _StayFinderRootFlow({required this.splashDuration});

  final Duration splashDuration;

  @override
  State<_StayFinderRootFlow> createState() => _StayFinderRootFlowState();
}

class _StayFinderRootFlowState extends State<_StayFinderRootFlow> {
  static const String _onboardingSeenKey = 'stayfinder_onboarding_seen_v1';
  _AppStage _stage = _AppStage.splash;

  Future<void> _onSplashDone() async {
    bool seenOnboarding = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seenOnboarding = prefs.getBool(_onboardingSeenKey) ?? false;
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _stage = seenOnboarding ? _AppStage.main : _AppStage.onboarding;
    });
  }

  Future<void> _markOnboardingSeen(_AppStage nextStage) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingSeenKey, true);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _stage = nextStage);
  }

  @override
  Widget build(BuildContext context) {
    final child = switch (_stage) {
      _AppStage.splash => SplashScreen(
        key: const ValueKey('splash'),
        duration: widget.splashDuration,
        onFinished: _onSplashDone,
      ),
      _AppStage.onboarding => OnboardingScreen(
        key: const ValueKey('onboarding'),
        onFindBoardingHouse: () => _markOnboardingSeen(_AppStage.main),
        onSignIn: () => _markOnboardingSeen(_AppStage.signIn),
      ),
      _AppStage.signIn => SignInScreen(
        key: const ValueKey('sign_in'),
        onSignedIn: () => setState(() => _stage = _AppStage.main),
        onContinueGuest: () => setState(() => _stage = _AppStage.main),
      ),
      _AppStage.main => const MainNavigationShell(
        key: ValueKey('main'),
      ),
    };

    return AnimatedSwitcher(
      duration: AppSpacing.motionNormal,
      child: child,
    );
  }
}
