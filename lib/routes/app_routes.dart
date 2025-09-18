// routes/app_routes.dart
import 'package:flutter/material.dart';
import 'package:kosha/presentation/screens/home_screen/home_screen.dart';
import 'package:kosha/presentation/screens/login_screen/mobile_screen.dart';
import 'package:kosha/presentation/screens/login_screen/otp_screen.dart';
import 'package:kosha/presentation/screens/splash_screen/splash_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String mobile = '/mobile';
  static const String otp = '/otp';
  static const String home = '/home';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case mobile:
        return MaterialPageRoute(builder: (_) => const MobileScreen());
      case otp:
        final mobile = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => OtpPage(mobile: mobile));
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
