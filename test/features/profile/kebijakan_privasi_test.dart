import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoaxcheck_app/features/profile/data/datasources/policy_remote_data_source.dart';
import 'package:hoaxcheck_app/features/profile/data/models/policy_model.dart';
import 'package:hoaxcheck_app/features/profile/presentation/pages/kebijakan_privasi_page.dart';

void main() {
  group('KebijakanPrivasiPage & PolicyModel Tests', () {
    test('PolicyModel.defaultByType returns default privacy policy', () {
      final policy = PolicyModel.defaultByType('privacy');
      expect(policy, isNotNull);
      expect(policy!.type, 'privacy');
      expect(policy.title, 'Data yang Kami Kumpulkan & Simpan');
      expect(policy.content, isNotEmpty);
    });

    test('PolicyRemoteDataSourceImpl falls back to default when Supabase is uninitialized', () async {
      final dataSource = PolicyRemoteDataSourceImpl();
      final policy = await dataSource.getPolicyByType('privacy');

      expect(policy, isNotNull);
      expect(policy!.id, PolicyModel.defaultPrivacyPolicy.id);
      expect(policy.title, PolicyModel.defaultPrivacyPolicy.title);
    });

    testWidgets('KebijakanPrivasiPage renders default privacy policy without error', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: KebijakanPrivasiPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kebijakan Privasi'), findsOneWidget);
      expect(find.text(PolicyModel.defaultPrivacyPolicy.title), findsOneWidget);
      expect(find.textContaining('Gagal memuat data'), findsNothing);
    });
  });
}
