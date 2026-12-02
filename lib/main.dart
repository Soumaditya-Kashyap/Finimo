import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'services/auth_repository.dart';
import 'services/home_repository.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.instance.loadSavedThemeMode();

  runApp(const FinimoApp());
}

class FinimoApp extends StatelessWidget {
  final AuthRepository? authRepository;
  final HomeRepository? homeRepository;

  const FinimoApp({
    super.key,
    this.authRepository,
    this.homeRepository,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveHomeRepository = homeRepository ?? MockHomeRepository();
    final effectiveAuthRepository = authRepository ?? HttpAuthRepository();

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: 'FINIMO',
          debugShowCheckedModeBanner: false,
          themeMode: themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          builder: (context, child) {
            final isLight = Theme.of(context).brightness == Brightness.light;
            final palette = AppColors.of(context);
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    isLight ? Brightness.dark : Brightness.light,
                systemNavigationBarColor: palette.canvasBase,
                systemNavigationBarIconBrightness:
                    isLight ? Brightness.dark : Brightness.light,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: SplashScreen(
            authRepository: effectiveAuthRepository,
            homeRepository: effectiveHomeRepository,
          ),
        );
      },
    );
  }
}
