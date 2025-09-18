// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kosha/core/constants/app_urls.dart';

import 'package:kosha/data/services/api_services.dart';
import 'package:kosha/state/auth_bloc/auth_bloc.dart';
import 'package:kosha/state/auth_bloc/auth_state.dart';
import 'core/constants/app_colors.dart';
import 'routes/app_routes.dart';
import 'data/repositories/auth_repository.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dio = Dio(BaseOptions(baseUrl: AppUrls.baseUrl));
    final secureStorage = const FlutterSecureStorage();
    final apiService = ApiService(dio, secureStorage);
    final authRepository = AuthRepository(apiService, secureStorage);

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(authRepository)),
      ],
      child: MaterialApp(
        navigatorKey: rootNavigatorKey,
        title: 'Kosha App',
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          textTheme: const TextTheme(bodyMedium: TextStyle(color: AppColors.primary)),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.generateRoute,
        builder: (context, child) {
          // Single place that reacts to AuthState and routes accordingly
          return BlocListener<AuthBloc, AuthState>(
            listenWhen: (prev, curr) => prev.runtimeType != curr.runtimeType,
            listener: (context, state) {
              final nav = rootNavigatorKey.currentState!;
              if (state is AuthAuthenticated) {
                nav.pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
              } else if (state is AuthUnauthenticated) {
                nav.pushNamedAndRemoveUntil(AppRoutes.mobile, (route) => false);
              }
            },
            child: child,
          );
        },
      ),
    );
  }
}
