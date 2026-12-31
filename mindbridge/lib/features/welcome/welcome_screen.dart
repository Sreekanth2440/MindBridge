import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindbridge/core/theme/app_colors.dart';
import 'package:mindbridge/core/widgets/mindbridge_button.dart';
import 'package:mindbridge/features/auth/screens/login_screen.dart';
import 'package:mindbridge/features/auth/screens/register_screen.dart';
import 'package:mindbridge/features/welcome/widgets/welcome_hero_illustration.dart';

/// Initial landing screen of the MindBridge application.
///
/// Contrasts a serene deep-navy twilight hero against a warm cream canvas
/// for an uncluttered, premium mental wellness first impression.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.sizeOf(context);
    final bool isCompactHeight = screenSize.height < 690;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.warmCream,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.warmCream,
        body: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Deep navy atmospheric hero curving into warm cream
                    _NightSkyHero(isCompact: isCompactHeight),

                    // Warm cream editorial copy and actions
                    SafeArea(
                      top: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              screenSize.width < 360 ? 24 : 30,
                              isCompactHeight ? 8 : 16,
                              screenSize.width < 360 ? 24 : 30,
                              isCompactHeight ? 18 : 26,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _EditorialCopy(isCompact: isCompactHeight),
                                SizedBox(height: isCompactHeight ? 24 : 34),
                                _ActionSection(
                                  onGetStarted: () => _openScreen(
                                    context,
                                    const RegisterScreen(),
                                  ),
                                  onLogIn: () => _openScreen(
                                    context,
                                    const LoginScreen(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NightSkyHero extends StatelessWidget {
  const _NightSkyHero({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: _TwilightSkyBackground()),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(
              top: isCompact ? 12 : 24,
              bottom: isCompact ? 38 : 48,
            ),
            child: WelcomeHeroSection(isCompact: isCompact),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: -1,
          child: ClipPath(
            clipper: _HorizonCurveClipper(),
            child: Container(
              height: 40,
              color: AppColors.warmCream,
            ),
          ),
        ),
      ],
    );
  }
}

class _EditorialCopy extends StatelessWidget {
  const _EditorialCopy({required this.isCompact});

  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          'Your safe space\nfor a calmer mind.',
          style: textTheme.headlineMedium?.copyWith(
            fontSize: isCompact ? 26 : 31,
            fontWeight: FontWeight.w800,
            color: AppColors.deepNavy,
            height: 1.16,
            letterSpacing: -0.7,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Text(
          'Track your daily moods, journal freely, and receive gentle '
          'AI-guided support crafted for students and young adults.',
          style: textTheme.bodyLarge?.copyWith(
            fontSize: 15,
            color: AppColors.textSecondary,
            height: 1.55,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ActionSection extends StatelessWidget {
  const _ActionSection({
    required this.onGetStarted,
    required this.onLogIn,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MindBridgeButton(
          label: 'Get Started',
          icon: Icons.arrow_forward_rounded,
          primaryColor: AppColors.deepNavy,
          onPressed: onGetStarted,
        ),
        const SizedBox(height: 12),
        MindBridgeButton(
          label: 'Log In',
          variant: MindBridgeButtonVariant.secondary,
          secondaryColor: AppColors.white,
          onPressed: onLogIn,
        ),
        const SizedBox(height: 18),
        Text(
          'For everyday emotional wellness — not a replacement for '
          'professional care or emergency services.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                color: AppColors.textMuted,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Deep navy sky with subtle soft-purple and muted-teal atmospheric glows.
class _TwilightSkyBackground extends StatelessWidget {
  const _TwilightSkyBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.deepNavy,
              AppColors.navySurface,
              Color(0xFF23254D),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -70,
              left: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.softPurple.withValues(alpha: 0.36),
                      AppColors.deepNavy.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.teal.withValues(alpha: 0.28),
                      AppColors.deepNavy.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizonCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, size.height)
      ..lineTo(0, 34)
      ..quadraticBezierTo(size.width * 0.5, -8, size.width, 34)
      ..lineTo(size.width, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
