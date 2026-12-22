import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/policy_model.dart';

// Ini adalah "kontrak" (interface). Nanti kalau ada implementasi lain (misal ambil dari API lain), 
// kita tinggal ikutin aturan di sini.
abstract class PolicyRemoteDataSource {
  Future<PolicyModel?> getPolicyByType(String type);
}

// Ini implementasi aslinya yang ngobrol langsung sama Supabase
class PolicyRemoteDataSourceImpl implements PolicyRemoteDataSource {
  final SupabaseClient? _client;

  PolicyRemoteDataSourceImpl({SupabaseClient? client}) : _client = client;

  SupabaseClient? get _supabaseClient {
    if (_client != null) return _client;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<PolicyModel?> getPolicyByType(String type) async {
    final client = _supabaseClient;
    if (client == null) {
      return PolicyModel.defaultByType(type);
    }

    try {
      // Mengambil 1 baris data (maybeSingle) dari tabel 'app_policies'
      // yang kolom 'type'-nya sama dengan parameter (misal: 'privacy')
      final response = await client
          .from('app_policies')
          .select()
          .eq('type', type)
          .maybeSingle();

      // Kalau datanya ada di database, ubah jadi bentuk PolicyModel
      if (response != null) {
        return PolicyModel.fromMap(response);
      }
    } catch (e) {
      // Fallback ke data default jika tabel belum dibuat (PGRST205) atau koneksi bermasalah
      debugPrint('Catatan PolicyRemoteDataSource: $e. Menggunakan data kebijakan default.');
    }

    return PolicyModel.defaultByType(type);
  }
}