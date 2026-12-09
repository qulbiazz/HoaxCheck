import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoaxcheck_app/app/app.dart';
import 'package:hoaxcheck_app/core/config/ml_config.dart';
import 'package:hoaxcheck_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:hoaxcheck_app/features/auth/presentation/pages/login_page.dart';
import 'package:hoaxcheck_app/features/auth/presentation/pages/register_page.dart';
import 'package:hoaxcheck_app/features/detection/presentation/pages/analysis_detail_page.dart';
import 'package:hoaxcheck_app/features/detection/presentation/pages/detection_page.dart';
import 'package:hoaxcheck_app/features/history/data/datasources/history_remote_data_source.dart';
import 'package:hoaxcheck_app/features/history/presentation/pages/history_page.dart';
import 'package:hoaxcheck_app/features/home/presentation/pages/home_page.dart';
import 'package:hoaxcheck_app/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:hoaxcheck_app/features/notification/presentation/pages/notification_page.dart';
import 'package:hoaxcheck_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:hoaxcheck_app/features/panduan/presentation/pages/guide_detail_page.dart';
import 'package:hoaxcheck_app/features/profile/presentation/pages/kebijakan_privasi_page.dart';
import 'package:hoaxcheck_app/features/profile/presentation/pages/laporkan_masalah_page.dart';
import 'package:hoaxcheck_app/features/profile/presentation/pages/profile_page.dart';
import 'package:hoaxcheck_app/features/profile/presentation/pages/tentang_hoaxcheck_page.dart';
import 'package:hoaxcheck_app/navigation/main_navigation.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late String originalMlApiUrl;

  setUp(() {
    originalMlApiUrl = MlConfig.mlApiUrl;
    MlConfig.mlApiUrl = '';
    SharedPreferences.setMockInitialValues({});
    NotificationRemoteDataSourceImpl.invalidateCache();
    HistoryRemoteDataSourceImpl.invalidateCache();
    themeNotifier.value = ThemeMode.light;
  });

  tearDown(() {
    MlConfig.mlApiUrl = originalMlApiUrl;
    themeNotifier.value = ThemeMode.light;
  });

  void configureMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Future<void> tapBack(WidgetTester tester) async {
    final appBarBack = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.arrow_back),
    );
    await tester.tap(appBarBack.first);
    await tester.pumpAndSettle();
  }

  group('E2E User Journey - HoaxCheck App', () {
    testWidgets(
      'E2E-01: Alur pengguna baru dari SplashPage -> OnboardingPage -> Lewati -> LoginPage & validasi form',
      (tester) async {
        configureMobileViewport(tester);

        await tester.pumpWidget(const HoaxCheckApp());

        // Tunggu animasi SplashPage selesai (durasi default 2600ms)
        await tester.pump(const Duration(milliseconds: 2700));
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingPage), findsOneWidget);

        // Ketuk tombol Lewati untuk menyelesaikan onboarding
        await tester.tap(find.text('Lewati'));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);

        // Uji validasi submit kosong pada form Login
        final loginBtn = find.text('Masuk');
        await tester.ensureVisible(loginBtn);
        await tester.tap(loginBtn);
        await tester.pumpAndSettle();

        expect(find.text('Email tidak boleh kosong'), findsOneWidget);
        expect(find.text('Password tidak boleh kosong'), findsOneWidget);
      },
    );

    testWidgets(
      'E2E-02: Alur navigasi autentikasi dari Splash (returning user) -> Login -> Register -> Forgot Password',
      (tester) async {
        configureMobileViewport(tester);
        SharedPreferences.setMockInitialValues({'has_seen_onboarding': true});

        await tester.pumpWidget(const HoaxCheckApp());
        await tester.pump(const Duration(milliseconds: 2700));
        await tester.pumpAndSettle();

        // Langsung masuk ke LoginPage tanpa Onboarding
        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(OnboardingPage), findsNothing);

        // Navigasi ke RegisterPage
        final registerLink = find.text('Daftar sekarang');
        await tester.ensureVisible(registerLink);
        await tester.tap(registerLink);
        await tester.pumpAndSettle();

        expect(find.byType(RegisterPage), findsOneWidget);
        expect(find.text('Daftar Akun'), findsOneWidget);

        // Kembali ke LoginPage lewat link Masuk
        final loginLink = find.text('Masuk');
        await tester.ensureVisible(loginLink);
        await tester.tap(loginLink);
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);

        // Navigasi ke ForgotPasswordPage
        final forgotLink = find.text('Lupa password?');
        await tester.ensureVisible(forgotLink);
        await tester.tap(forgotLink);
        await tester.pumpAndSettle();

        expect(find.byType(ForgotPasswordPage), findsOneWidget);
      },
    );

    testWidgets(
      'E2E-03: Alur navigasi utama lintas tab (Beranda -> Panduan -> Deteksi -> Riwayat -> Profile)',
      (tester) async {
        configureMobileViewport(tester);

        await tester.pumpWidget(
          const HoaxCheckApp(initialIndex: 0, initialPage: 'main'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(MainNavigation), findsOneWidget);
        expect(find.byType(HomePage), findsOneWidget);
        expect(find.text('Aksi Cepat'), findsOneWidget);

        // Buka halaman Panduan dari Aksi Cepat
        final panduanCard = find.text('Panduan');
        await tester.ensureVisible(panduanCard);
        await tester.tap(panduanCard);
        await tester.pumpAndSettle();

        expect(find.byType(GuideDetailPage), findsOneWidget);

        // Kembali ke Beranda
        await tapBack(tester);
        expect(find.byType(HomePage), findsOneWidget);

        // Pindah ke tab Deteksi
        await tester.tap(find.text('Deteksi'));
        await tester.pumpAndSettle();
        expect(find.byType(DetectionPage), findsOneWidget);

        // Pindah ke tab Riwayat
        await tester.tap(find.text('Riwayat'));
        await tester.pumpAndSettle();
        expect(find.byType(HistoryPage), findsOneWidget);

        // Pindah ke tab Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.byType(ProfilePage), findsOneWidget);
      },
    );

    testWidgets(
      'E2E-04: Alur deteksi hoaks End-to-End -> halaman Detail Analisis -> sinkronisasi otomatis ke Notifikasi',
      (tester) async {
        configureMobileViewport(tester);

        await tester.pumpWidget(
          const HoaxCheckApp(initialIndex: 0, initialPage: 'main'),
        );
        await tester.pumpAndSettle();

        // Pindah ke tab Deteksi
        await tester.tap(find.text('Deteksi'));
        await tester.pumpAndSettle();
        expect(find.byType(DetectionPage), findsOneWidget);

        const hoaxSample =
            'AWAS DARURAT! Pemerintah bagikan saldo dana gratis klik bit.ly/klaim-dana sebarkan!';
        final inputField = find.byType(TextField);
        await tester.enterText(inputField, hoaxSample);
        await tester.pump();

        expect(find.text('${hoaxSample.length} / 2000'), findsOneWidget);

        // Jalankan analisis
        final analyzeBtn = find.text('Periksa Sekarang');
        await tester.ensureVisible(analyzeBtn);
        await tester.tap(analyzeBtn);
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pumpAndSettle();

        // Verifikasi halaman Detail Analisis terbuka dengan status Terindikasi Hoaks
        expect(find.byType(AnalysisDetailPage), findsOneWidget);
        expect(find.text('Detail Analisis'), findsOneWidget);
        expect(find.text('Terindikasi Hoaks'), findsOneWidget);

        // Kembali ke tab Deteksi dan buka Pusat Notifikasi dari AppHeader
        await tapBack(tester);

        final notifBell = find.byIcon(Icons.notifications_outlined).first;
        await tester.tap(notifBell);
        await tester.pumpAndSettle();

        expect(find.byType(NotificationPage), findsOneWidget);
        expect(find.text('Hasil Analisis: Terindikasi Hoaks'), findsOneWidget);
        expect(find.text('Verifikasi Teks'), findsOneWidget);
      },
    );

    testWidgets(
      'E2E-05: Alur validasi input kosong, tombol Bersihkan, dan deteksi berita valid',
      (tester) async {
        configureMobileViewport(tester);

        await tester.pumpWidget(
          const HoaxCheckApp(initialIndex: 1, initialPage: 'main'),
        );
        await tester.pumpAndSettle();

        // Tekan Periksa Sekarang saat input kosong
        final analyzeBtn = find.text('Periksa Sekarang');
        await tester.ensureVisible(analyzeBtn);
        await tester.tap(analyzeBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Masukkan teks berita atau pesan terlebih dahulu.'),
          findsOneWidget,
        );

        // Masukkan teks lalu tekan Bersihkan
        final inputField = find.byType(TextField);
        await tester.enterText(inputField, 'Teks uji sementara');
        await tester.pump();
        expect(find.text('18 / 2000'), findsOneWidget);

        await tester.tap(find.text('Bersihkan'));
        await tester.pump();
        expect(find.text('0 / 2000'), findsOneWidget);

        // Masukkan berita objektif/valid dan analisis
        const validSample =
            'Kementerian Keuangan merilis laporan realisasi APBN kuartal ketiga melalui siaran pers resmi di Jakarta.';
        await tester.enterText(inputField, validSample);
        await tester.pump();

        await tester.ensureVisible(analyzeBtn);
        await tester.tap(analyzeBtn);
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pumpAndSettle();

        expect(find.byType(AnalysisDetailPage), findsOneWidget);
        expect(find.text('Informasi Valid'), findsOneWidget);
        expect(find.text('92%'), findsOneWidget);
      },
    );

    testWidgets(
      'E2E-06: Alur halaman Profile (Toggle Mode Gelap, Tentang HoaxCheck, Kebijakan Privasi, Laporkan Masalah)',
      (tester) async {
        configureMobileViewport(tester);

        await tester.pumpWidget(
          const HoaxCheckApp(initialIndex: 3, initialPage: 'main'),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ProfilePage), findsOneWidget);
        expect(themeNotifier.value, ThemeMode.light);

        // Toggle Mode Gelap
        await tester.tap(find.text('Mode Gelap'));
        await tester.pumpAndSettle();
        expect(themeNotifier.value, ThemeMode.dark);

        // Kembalikan ke Mode Terang
        await tester.tap(find.text('Mode Gelap'));
        await tester.pumpAndSettle();
        expect(themeNotifier.value, ThemeMode.light);

        // Buka Tentang HoaxCheck
        final aboutItem = find.text('Tentang HoaxCheck');
        await tester.ensureVisible(aboutItem);
        await tester.tap(aboutItem);
        await tester.pumpAndSettle();
        expect(find.byType(TentangHoaxCheckPage), findsOneWidget);
        await tapBack(tester);

        // Buka Kebijakan Privasi
        final privacyItem = find.text('Kebijakan Privasi');
        await tester.ensureVisible(privacyItem);
        await tester.tap(privacyItem);
        await tester.pumpAndSettle();
        expect(find.byType(KebijakanPrivasiPage), findsOneWidget);
        await tapBack(tester);

        // Buka Laporkan Masalah & uji validasi form kosong
        final reportItem = find.text('Laporkan Masalah');
        await tester.ensureVisible(reportItem);
        await tester.tap(reportItem);
        await tester.pumpAndSettle();
        expect(find.byType(LaporkanMasalahPage), findsOneWidget);

        final submitReportBtn = find.text('Kirim Laporan');
        await tester.ensureVisible(submitReportBtn);
        await tester.tap(submitReportBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Harap pilih jenis masalah terlebih dahulu'),
          findsOneWidget,
        );
      },
    );
  });
}
