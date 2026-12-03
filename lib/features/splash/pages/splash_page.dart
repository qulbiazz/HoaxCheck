import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../app/theme.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../navigation/main_navigation.dart';
import '../../auth/presentation/pages/login_page.dart';
import '../../onboarding/presentation/pages/onboarding_page.dart';
import '../widgets/splash_logo.dart';
import '../widgets/splash_loading.dart';
import '../widgets/splash_footer.dart';

class SplashPage extends StatefulWidget {
  final Future<bool> Function()? hasActiveSessionOverride;
  final Future<bool> Function()? hasLoggedInOverride;
  final Future<bool> Function()? hasSeenOnboardingOverride;
  final Duration splashDuration;

  const SplashPage({
    super.key,
    this.hasActiveSessionOverride,
    this.hasLoggedInOverride,
    this.hasSeenOnboardingOverride,
    this.splashDuration = const Duration(milliseconds: 2600),
  });

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.splashDuration,
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.9, curve: Curves.easeInOut),
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToNextScreen();
      }
    });
  }

  Future<bool> _checkActiveSession() async {
    if (widget.hasActiveSessionOverride != null) {
      return widget.hasActiveSessionOverride!();
    }
    try {
      return Supabase.instance.client.auth.currentSession != null;
    } catch (e) {
      debugPrint('Supabase session check error pada SplashPage: $e');
      return false;
    }
  }

  Future<void> _navigateToNextScreen() async {
    if (!mounted) return;

    try {
      final hasActiveSession = await _checkActiveSession();
      final hasEverLoggedIn = await (widget.hasLoggedInOverride?.call() ??
          StorageService.hasLoggedIn());
      final hasSeenOnboarding = await (widget.hasSeenOnboardingOverride?.call() ??
          StorageService.hasSeenOnboarding());

      if (!mounted) return;

      // 1. Jika masih memiliki sesi login aktif -> langsung ke halaman utama
      if (hasActiveSession) {
        await StorageService.markUserEnteredApp();
        if (!mounted) return;
        _navigateWithFade(const MainNavigation());
        return;
      }

      // 2. Jika user sudah pernah masuk/login atau menyelesaikan onboarding -> langsung ke Login Page
      if (hasEverLoggedIn || hasSeenOnboarding) {
        if (!hasSeenOnboarding) {
          await StorageService.setHasSeenOnboarding(true);
        }
        if (!mounted) return;
        _navigateWithFade(const LoginPage());
        return;
      }
    } catch (e) {
      debugPrint('Routing error pada SplashPage: $e');
    }

    // 3. Pengguna baru (install pertama kali / install ulang setelah hapus aplikasi) -> tampilkan Onboarding
    if (!mounted) return;
    _navigateWithFade(const OnboardingPage());
  }

  void _navigateWithFade(Widget destination) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppDarkColors.primary : const Color(0xFF006B4D);
    final backgroundColor = isDark ? AppDarkColors.neutral : const Color(0xFFFAFCFB);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Background Gradient Glow at the Top
          Positioned(
            top: -80,
            left: 0,
            right: 0,
            height: 380,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topCenter,
                  radius: 1.2,
                  colors: isDark
                      ? [
                          primaryColor.withValues(alpha: 0.25),
                          backgroundColor.withValues(alpha: 0.0),
                        ]
                      : [
                          const Color(0xFFD8F3EA),
                          const Color(0xFFEEF9F5),
                          backgroundColor.withValues(alpha: 0.0),
                        ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // Main Content Centered
          SafeArea(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            children: [
                              const Spacer(flex: 4),
                              SplashLogo(
                                isDark: isDark,
                                primaryColor: primaryColor,
                              ),
                              const SizedBox(height: 48),
                              SplashLoading(
                                progressAnimation: _progressAnimation,
                                isDark: isDark,
                                primaryColor: primaryColor,
                              ),
                              const SizedBox(height: 28),
                              SplashFooter(
                                isDark: isDark,
                                primaryColor: primaryColor,
                              ),
                              const Spacer(flex: 3),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}