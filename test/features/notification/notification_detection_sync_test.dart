import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoaxcheck_app/features/detection/data/datasources/detection_remote_data_source.dart';
import 'package:hoaxcheck_app/features/detection/domain/entities/detection_entity.dart';
import 'package:hoaxcheck_app/features/notification/data/datasources/notification_remote_data_source.dart';
import 'package:hoaxcheck_app/features/notification/presentation/pages/notification_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NotificationRemoteDataSourceImpl.invalidateCache();
  });

  group('Detection -> Notification integration & cache invalidation', () {
    test(
      'saveDetection menyimpan notifikasi hasil deteksi dan menginvalidasi cache notifikasi',
      () async {
        final notifDataSource = NotificationRemoteDataSourceImpl();

        // Warm cache sebelum deteksi dilakukan
        final initialItems = await notifDataSource.getNotifications();
        expect(initialItems, isEmpty);

        final initialRevision = NotificationRemoteDataSourceImpl.revision.value;

        final detectionDataSource = DetectionRemoteDataSourceImpl();
        const entity = DetectionEntity(
          text: 'Bantuan sosial cair hari ini klik tautan berikut untuk klaim segera',
          confidenceScore: 0.91,
          status: 'Terindikasi Hoaks',
          isHoax: true,
          analysisId: '#HC-TEST-1',
          analysisTimeSeconds: 0.8,
          indicators: ['Pola pesan berantai'],
        );

        await detectionDataSource.saveDetection(entity);

        expect(
          NotificationRemoteDataSourceImpl.revision.value,
          greaterThan(initialRevision),
        );

        // Tanpa forceRefresh=true pun, cache sudah diinvalidasi sehingga notifikasi baru langsung muncul
        final updatedItems = await notifDataSource.getNotifications();
        expect(updatedItems.length, 1);
        expect(updatedItems.first.title, 'Hasil Analisis: Terindikasi Hoaks');
        expect(updatedItems.first.tagLabel, 'Verifikasi Teks');
        expect(updatedItems.first.description, contains('Terindikasi Hoaks (91%)'));
        expect(updatedItems.first.isUnread, isTrue);
      },
    );

    test(
      'markAsRead dan markAllAsRead memperbarui status baca secara persisten di penyimpanan lokal',
      () async {
        final notifDataSource = NotificationRemoteDataSourceImpl();

        await notifDataSource.addNotification(
          title: 'Hasil Analisis: Informasi Valid',
          description: 'Pemeriksaan teks "Berita resmi" selesai: Informasi Valid (95%).',
          tagLabel: 'Verifikasi Teks',
        );
        await notifDataSource.addNotification(
          title: 'Hasil Analisis: Terindikasi Hoaks',
          description: 'Pemeriksaan teks "Hadiah gratis" selesai: Terindikasi Hoaks (89%).',
          tagLabel: 'Verifikasi Teks',
        );

        var items = await notifDataSource.getNotifications();
        expect(items.length, 2);
        expect(items.where((n) => n.isUnread).length, 2);

        await notifDataSource.markAsRead(items.first.id);
        items = await notifDataSource.getNotifications();
        expect(items.first.isUnread, isFalse);
        expect(items.last.isUnread, isTrue);

        await notifDataSource.markAllAsRead();
        items = await notifDataSource.getNotifications(forceRefresh: true);
        expect(items.every((n) => !n.isUnread), isTrue);
      },
    );

    testWidgets(
      'NotificationPage menampilkan hasil deteksi yang baru disimpan',
      (tester) async {
        final detectionDataSource = DetectionRemoteDataSourceImpl();
        await detectionDataSource.saveDetection(
          const DetectionEntity(
            text: 'Kementerian Kesehatan merilis laporan vaksinasi nasional terbaru',
            confidenceScore: 0.96,
            status: 'Informasi Valid',
            isHoax: false,
            analysisId: '#HC-TEST-2',
            analysisTimeSeconds: 0.6,
            indicators: ['Sumber resmi'],
          ),
        );

        await tester.pumpWidget(
          const MaterialApp(
            home: NotificationPage(),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Hasil Analisis: Informasi Valid'), findsOneWidget);
        expect(find.text('Verifikasi Teks'), findsOneWidget);
        expect(
          find.textContaining('Informasi Valid (96%)'),
          findsOneWidget,
        );
      },
    );
  });
}
