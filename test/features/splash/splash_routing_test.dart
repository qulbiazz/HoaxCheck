import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoaxcheck_app/core/services/storage_service.dart';
import 'package:hoaxcheck_app/features/auth/presentation/pages/login_page.dart';
import 'package:hoaxcheck_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:hoaxcheck_app/features/splash/pages/splash_page.dart';
import 'package:hoaxcheck_app/navigation/main_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('StorageService onboarding & login persistence', () {
    test('fresh install returns false for onboarding and login flags', () async {
      SharedPreferences.setMockInitialValues({});

      expect(await StorageService.hasSeenOnboarding(), isFalse);
      expect(await StorageService.hasLoggedIn(), isFalse);
    });

    test('markUserEnteredApp persists both onboarding and login flags', () async {
      SharedPreferences.setMockInitialValues({});

      await StorageService.markUserEnteredApp();

      expect(await StorageService.hasSeenOnboarding(), isTrue);
      expect(await StorageService.hasLoggedIn(), isTrue);
    });
  });

  group('SplashPage startup routing', () {
    testWidgets('shows OnboardingPage on first install', (tester) async {
      SharedPreferences.setMockInitialValues({});

      await tester.pumpWidget(
        MaterialApp(
          home: SplashPage(
            hasActiveSessionOverride: () async => false,
            splashDuration: const Duration(milliseconds: 50),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingPage), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
    });

    testWidgets(
      'skips OnboardingPage and opens LoginPage when user has seen onboarding',
      (tester) async {
        SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});

        await tester.pumpWidget(
          MaterialApp(
            home: SplashPage(
              hasActiveSessionOverride: () async => false,
              splashDuration: const Duration(milliseconds: 50),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(OnboardingPage), findsNothing);
      },
    );

    testWidgets(
      'skips OnboardingPage and opens LoginPage when user has logged in before',
      (tester) async {
        SharedPreferences.setMockInitialValues({'has_logged_in': true});

        await tester.pumpWidget(
          MaterialApp(
            home: SplashPage(
              hasActiveSessionOverride: () async => false,
              splashDuration: const Duration(milliseconds: 50),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(OnboardingPage), findsNothing);
        expect(await StorageService.hasSeenOnboarding(), isTrue);
      },
    );

    testWidgets(
      'still skips OnboardingPage when Supabase is uninitialized if user already entered',
      (tester) async {
        SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});

        await tester.pumpWidget(
          const MaterialApp(
            home: SplashPage(
              splashDuration: Duration(milliseconds: 50),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(OnboardingPage), findsNothing);
      },
    );

    testWidgets(
      'opens MainNavigation and persists flags when user has active session',
      (tester) async {
        SharedPreferences.setMockInitialValues({});

        await tester.pumpWidget(
          MaterialApp(
            home: SplashPage(
              hasActiveSessionOverride: () async => true,
              splashDuration: const Duration(milliseconds: 50),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 700));

        expect(find.byType(MainNavigation), findsOneWidget);
        expect(find.byType(OnboardingPage), findsNothing);
        expect(await StorageService.hasSeenOnboarding(), isTrue);
        expect(await StorageService.hasLoggedIn(), isTrue);
      },
    );
  });

  group('OnboardingPage persistence', () {
    testWidgets(
      'tapping Lewati awaits and persists has_seen_onboarding before navigating to LoginPage',
      (tester) async {
        SharedPreferences.setMockInitialValues({});

        await tester.pumpWidget(
          const MaterialApp(
            home: OnboardingPage(),
          ),
        );

        await tester.tap(find.text('Lewati'));
        await tester.pumpAndSettle();

        expect(await StorageService.hasSeenOnboarding(), isTrue);
        expect(find.byType(LoginPage), findsOneWidget);
      },
    );
  });
}
