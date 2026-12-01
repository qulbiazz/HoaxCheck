
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../navigation/main_navigation.dart';
import '../features/history/presentation/pages/history_detail_page.dart';
import '../features/detection/presentation/pages/analysis_detail_page.dart';
import '../features/splash/pages/splash_page.dart';
import 'theme.dart';

final ValueNotifier<ThemeMode> themeNotifier =
    ValueNotifier(ThemeMode.light);

Future<void> loadSavedThemeMode() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('is_dark_mode') ?? false;
    themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  } catch (_) {}
}

Future<void> setThemeMode(ThemeMode mode) async {
  themeNotifier.value = mode;
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', mode == ThemeMode.dark);
  } catch (_) {}
}

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class HoaxCheckApp extends StatelessWidget {
  final int initialIndex;
  final String? initialPage;

  const HoaxCheckApp({
    super.key,
    this.initialIndex = 0,
    this.initialPage,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        final Widget homeWidget;

        if (initialPage == 'history_detail') {
          homeWidget = const HistoryDetailPage();
        } else if (initialPage == 'analysis_detail') {
          homeWidget = const AnalysisDetailPage();
        } else {
          homeWidget = MainNavigation(initialIndex: initialIndex);
        }

        final isDark = currentMode == ThemeMode.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  systemNavigationBarColor: Color(0xFF171A1C),
                  systemNavigationBarIconBrightness: Brightness.light,
                )
              : const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  systemNavigationBarColor: Colors.white,
                  systemNavigationBarIconBrightness: Brightness.dark,
                ),
          child: MaterialApp(
            navigatorKey: appNavigatorKey,
            debugShowCheckedModeBanner: false,
            title: 'HoaxCheck',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: currentMode,
            home: initialPage == null
                ? const SplashPage()
                : homeWidget,
          ),
        );
      },
    );
  }
}
