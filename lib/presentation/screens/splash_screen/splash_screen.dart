import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:kosha/state/auth_bloc/auth_bloc.dart';
import 'package:kosha/state/auth_bloc/auth_event.dart';
import 'package:kosha/state/auth_bloc/auth_state.dart';
import '../../../core/constants/app_colors.dart';

import '../../../routes/app_routes.dart';
import '../../widgets/rotating_pattern.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Animation controller for scaling effect (affects logo_circle.svg size)
  late final AnimationController _scaleCtrl;
  // Animation for scaling from 3.0 to 1.0 (controls size change)
  late final Animation<double> _scaleAnim;
  // Animation controller for fade-out effect
  late final AnimationController _fadeCtrl;
  // Animation for fading out the entire splash screen
  late final Animation<double> _fadeOut;

  // Duration for the fade-out animation
  static const _fadeDuration = Duration(milliseconds: 0);

  @override
  void initState() {
    super.initState();

    // Initialize scaling animation controller (runs once for 1200ms)
    _scaleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..forward(); // Start scaling animation immediately

    // Define scaling animation: changes size from 3x to 1x with easing curve
    // This is where the size change is defined for logo_circle.svg
    _scaleAnim = Tween<double>(begin: 3.0, end: 0.5).animate(
      CurvedAnimation(parent: _scaleCtrl, curve: Curves.ease),
    );

    // Initialize fade animation controller
    _fadeCtrl = AnimationController(vsync: this, duration: _fadeDuration);
    // Define fade animation: fades from opaque (1.0) to transparent (0.0)
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: Curves.ease),
    );

    // Delay to start fade-out and check auth status after 1500ms
    Future.delayed(const Duration(milliseconds: 5000), () {
      if (!mounted) return;
      _fadeCtrl.forward(); // Start fade-out animation
      Future.delayed(_fadeDuration, () {
        if (mounted) {
          // Trigger auth status check after fade completes
          context.read<AuthBloc>().add(CheckAuthStatusEvent());
        }
      });
    });
  }

  @override
  void dispose() {
    // Clean up animation controllers
    _scaleCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // Listen for auth state changes to navigate to appropriate screen
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          Navigator.pushReplacementNamed(context, AppRoutes.home);
        } else if (state is AuthUnauthenticated) {
          Navigator.pushReplacementNamed(context, AppRoutes.mobile);
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent, // Allows background to show through
        body: Stack(
          fit: StackFit.expand, // Stack fills entire screen
          children: [
            // Apply fade-out animation to the entire splash content
            FadeTransition(
              opacity: _fadeOut,
              child: _IntroBackground(
                child: Stack(
                  alignment: Alignment.center, // Center all children
                  children: [
                    // Apply scaling animation only to RotatingPattern (logo_circle.svg)
                    // THIS IS WHERE THE SIZE CHANGE HAPPENS FOR logo_circle.svg
                    AnimatedBuilder(
                      animation: _scaleAnim,
                      builder: (_, __) {
                        return Transform.scale(
                          scale: _scaleAnim.value, // Scales from 3.0 to 1.0
                          child: RotatingPattern(
                            patternAsset: 'assets/logos/logo_circle.svg',
                          ),
                        );
                      },
                    ),
                    // kosha.svg logo: fixed size and position, NOT affected by scaling
                    SvgPicture.asset(
                      'assets/logos/kosha.svg',
                      width: 200, // Fixed width
                      fit: BoxFit.contain, // Maintain aspect ratio
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Background with radial gradient
class _IntroBackground extends StatelessWidget {
  const _IntroBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, 0),
          radius: 0.5,
          colors: [AppColors.primary, AppColors.secondary],
          stops: [0.25, 1.0],
        ),
      ),
      child: SizedBox.expand(child: child), // Expand to fill screen
    );
  }
}