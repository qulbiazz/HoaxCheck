import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications({bool forceRefresh = false});
  Future<void> markAsRead(String id);
  Future<void> markAllAsRead();
  Future<void> addNotification({
    required String title,
    required String description,
    required String tagLabel,
    String? timeLabel,
    String? userId,
  });
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final SupabaseClient? _client;

  static const String _localNotificationsKey = 'hoaxcheck_local_notifications_v1';
  static const String _readIdsKey = 'hoaxcheck_read_notification_ids_v1';
  static const int _maxLocalNotifications = 50;
  static int _localIdCounter = 0;

  // In-memory cache notifikasi
  static List<NotificationModel>? _cachedNotifications;
  static DateTime? _cacheTimestamp;
  static const Duration _cacheDuration = Duration(seconds: 30);

  /// Notifier untuk memicu refresh otomatis di halaman notifikasi saat ada perubahan
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  NotificationRemoteDataSourceImpl({SupabaseClient? client}) : _client = client;

  SupabaseClient? get supabaseClient {
    if (_client != null) return _client;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static void invalidateCache() {
    _cachedNotifications = null;
    _cacheTimestamp = null;
    revision.value++;
  }

  @override
  Future<List<NotificationModel>> getNotifications({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cachedNotifications != null &&
        _cacheTimestamp != null &&
        DateTime.now().difference(_cacheTimestamp!) < _cacheDuration) {
      return List<NotificationModel>.from(_cachedNotifications!);
    }

    final client = supabaseClient;
    final user = client?.auth.currentUser;
    final readIds = await _getReadIds();
    final localItems = await _getLocalNotifications(user?.id, readIds);
    final List<NotificationModel> remoteItems = [];

    if (client != null) {
      try {
        final rows = await _fetchRemoteNotifications(client, user);
        for (final row in rows) {
          final model = NotificationModel.fromJson(row);
          remoteItems.add(
            readIds.contains(model.id) ? model.copyWith(isUnread: false) : model,
          );
        }
      } catch (e) {
        debugPrint('Error fetch notifications dari Supabase: $e');
      }
    }

    final merged = <NotificationModel>[...remoteItems];

    // Gabungkan notifikasi lokal yang belum ada di hasil Supabase (misal saat offline/insert gagal)
    for (final localItem in localItems) {
      final existsInRemote = merged.any(
        (remote) =>
            remote.id == localItem.id ||
            (_isSameContent(remote, localItem) &&
                _isCloseInTime(remote.createdAt, localItem.createdAt)),
      );
      if (!existsInRemote) {
        merged.add(localItem);
      }
    }

    // Lengkapi hasil deteksi dari user_histories yang belum memiliki entri notifikasi
    if (client != null) {
      try {
        final historyRows = await _fetchRecentHistories(client, user);
        for (final row in historyRows) {
          final synthesized = _notificationFromHistoryRow(row, readIds);
          if (synthesized == null) continue;

          final alreadyExists = merged.any(
            (item) =>
                item.id == synthesized.id ||
                (item.tagLabel.toLowerCase().contains('verifikasi') &&
                    item.description.trim() == synthesized.description.trim()),
          );
          if (!alreadyExists) {
            merged.add(synthesized);
          }
        }
      } catch (e) {
        debugPrint('Catatan sinkronisasi notifikasi dari riwayat: $e');
      }
    }

    merged.sort(
      (a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)),
    );

    _cachedNotifications = List<NotificationModel>.from(merged);
    _cacheTimestamp = DateTime.now();
    return merged;
  }

  Future<List<Map<String, dynamic>>> _fetchRemoteNotifications(
    SupabaseClient client,
    User? user,
  ) async {
    try {
      final dynamic response;
      if (user != null) {
        response = await client
            .from('notifications')
            .select()
            .or('user_id.eq.${user.id},user_id.is.null')
            .order('created_at', ascending: false);
      } else {
        response = await client
            .from('notifications')
            .select()
            .isFilter('user_id', null)
            .order('created_at', ascending: false);
      }
      if (response is List) {
        return response.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {
      // Fallback jika skema tabel notifications belum memiliki kolom user_id
      final dynamic response = await client
          .from('notifications')
          .select()
          .order('created_at', ascending: false);
      if (response is List) {
        return response.whereType<Map<String, dynamic>>().toList();
      }
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> _fetchRecentHistories(
    SupabaseClient client,
    User? user,
  ) async {
    try {
      dynamic response;
      if (user != null) {
        response = await client
            .from('user_histories')
            .select()
            .eq('user_id', user.id)
            .order('tested_at', ascending: false)
            .limit(20);
      } else {
        response = await client
            .from('user_histories')
            .select()
            .isFilter('user_id', null)
            .order('tested_at', ascending: false)
            .limit(20);
      }
      if (response is List && response.isNotEmpty) {
        return response.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {}

    try {
      final dynamic response = await client
          .from('user_histories')
          .select()
          .order('tested_at', ascending: false)
          .limit(20);
      if (response is List) {
        return response.whereType<Map<String, dynamic>>().toList();
      }
    } catch (_) {}

    return [];
  }

  NotificationModel? _notificationFromHistoryRow(
    Map<String, dynamic> row,
    Set<String> readIds,
  ) {
    final rawText = (row['snippet'] ?? row['title'] ?? '').toString().trim();
    if (rawText.isEmpty) return null;

    final isHoax = row['is_hoax'] == true;
    final classification = row['classification']?.toString().trim().isNotEmpty == true
        ? row['classification'].toString()
        : (isHoax ? 'Terindikasi Hoaks' : 'Informasi Valid');
    final confidenceStr = row['confidence_str']?.toString().trim().isNotEmpty == true
        ? row['confidence_str'].toString()
        : '0%';
    final shortTitle = rawText.length > 50 ? '${rawText.substring(0, 50)}...' : rawText;

    DateTime? testedAt;
    if (row['tested_at'] != null) {
      try {
        testedAt = DateTime.parse(row['tested_at'].toString()).toLocal();
      } catch (_) {}
    }

    final rawId = row['id']?.toString() ?? shortTitle.hashCode.toString();
    final synthId = 'history_$rawId';

    return NotificationModel(
      id: synthId,
      userId: row['user_id']?.toString(),
      title: isHoax
          ? 'Hasil Analisis: Terindikasi Hoaks'
          : 'Hasil Analisis: Informasi Valid',
      description: 'Pemeriksaan teks "$shortTitle" selesai: $classification ($confidenceStr).',
      timeLabel: 'Baru saja',
      tagLabel: 'Verifikasi Teks',
      isUnread: !readIds.contains(synthId),
      createdAt: testedAt,
    );
  }

  bool _isSameContent(NotificationModel a, NotificationModel b) {
    return a.title.trim() == b.title.trim() &&
        a.description.trim() == b.description.trim() &&
        a.tagLabel.trim() == b.tagLabel.trim();
  }

  bool _isCloseInTime(DateTime? a, DateTime? b) {
    if (a == null || b == null) return true;
    return a.difference(b).abs() < const Duration(minutes: 5);
  }

  @override
  Future<void> markAsRead(String id) async {
    if (_cachedNotifications != null) {
      _cachedNotifications = _cachedNotifications!
          .map((n) => n.id == id ? n.copyWith(isUnread: false) : n)
          .toList();
      _cacheTimestamp = DateTime.now();
    }

    await _saveReadId(id);
    await _markLocalAsRead(id);

    final client = supabaseClient;
    if (client == null || id.startsWith('local_') || id.startsWith('history_')) {
      return;
    }

    try {
      await client
          .from('notifications')
          .update({'is_unread': false})
          .eq('id', id);
    } catch (e) {
      debugPrint('Error markAsRead notification: $e');
    }
  }

  @override
  Future<void> markAllAsRead() async {
    final idsToMark = <String>{};
    if (_cachedNotifications != null) {
      for (final item in _cachedNotifications!) {
        idsToMark.add(item.id);
      }
      _cachedNotifications =
          _cachedNotifications!.map((n) => n.copyWith(isUnread: false)).toList();
      _cacheTimestamp = DateTime.now();
    }

    await _markAllLocalAsRead(extraReadIds: idsToMark);

    final client = supabaseClient;
    if (client == null) return;

    try {
      final user = client.auth.currentUser;
      if (user != null) {
        await client
            .from('notifications')
            .update({'is_unread': false})
            .or('user_id.eq.${user.id},user_id.is.null');
      } else {
        await client
            .from('notifications')
            .update({'is_unread': false})
            .isFilter('user_id', null);
      }
    } catch (e) {
      debugPrint('Error markAllAsRead notifications: $e');
    }
  }

  @override
  Future<void> addNotification({
    required String title,
    required String description,
    required String tagLabel,
    String? timeLabel,
    String? userId,
  }) async {
    final now = DateTime.now();
    final effectiveTimeLabel = timeLabel ?? 'Baru saja';
    final client = supabaseClient;
    final effectiveUserId = userId ?? client?.auth.currentUser?.id;

    final localItem = NotificationModel(
      id: 'local_${now.microsecondsSinceEpoch}_${++_localIdCounter}',
      userId: effectiveUserId,
      title: title,
      description: description,
      timeLabel: effectiveTimeLabel,
      tagLabel: tagLabel,
      isUnread: true,
      createdAt: now,
    );

    await _saveLocalNotification(localItem);

    if (client != null) {
      final payload = <String, dynamic>{
        if (effectiveUserId != null) 'user_id': effectiveUserId,
        'title': title,
        'description': description,
        'time_label': effectiveTimeLabel,
        'tag_label': tagLabel,
        'is_unread': true,
      };

      try {
        await client.from('notifications').insert(payload);
      } catch (e) {
        if (payload.containsKey('user_id')) {
          try {
            final fallbackPayload = Map<String, dynamic>.from(payload)
              ..remove('user_id');
            await client.from('notifications').insert(fallbackPayload);
          } catch (innerErr) {
            debugPrint('Error insert notification ke Supabase: $innerErr');
          }
        } else {
          debugPrint('Error insert notification ke Supabase: $e');
        }
      }
    }

    invalidateCache();
  }

  Future<Set<String>> _getReadIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_readIdsKey) ?? const [];
      return list.toSet();
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveReadId(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = (prefs.getStringList(_readIdsKey) ?? const []).toSet();
      current.add(id);
      await prefs.setStringList(_readIdsKey, current.toList());
    } catch (_) {}
  }

  Future<List<NotificationModel>> _getLocalNotifications(
    String? currentUserId,
    Set<String> readIds,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localNotificationsKey);
      if (raw == null || raw.isEmpty) return [];

      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];

      return decoded
          .whereType<Map<String, dynamic>>()
          .map((map) {
            final item = NotificationModel.fromJson(map);
            return readIds.contains(item.id)
                ? item.copyWith(isUnread: false)
                : item;
          })
          .where(
            (item) =>
                item.userId == null ||
                currentUserId == null ||
                item.userId == currentUserId,
          )
          .toList();
    } catch (e) {
      debugPrint('Error membaca local notifications: $e');
      return [];
    }
  }

  Future<void> _saveLocalNotification(NotificationModel item) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localNotificationsKey);
      final List<Map<String, dynamic>> current = [];
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          current.addAll(decoded.whereType<Map<String, dynamic>>());
        }
      }

      current.insert(0, item.toJson());
      if (current.length > _maxLocalNotifications) {
        current.removeRange(_maxLocalNotifications, current.length);
      }
      await prefs.setString(_localNotificationsKey, jsonEncode(current));
    } catch (e) {
      debugPrint('Error menyimpan local notification: $e');
    }
  }

  Future<void> _markLocalAsRead(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localNotificationsKey);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final updated = decoded.whereType<Map<String, dynamic>>().map((map) {
        if (map['id']?.toString() == id) {
          return {...map, 'is_unread': false};
        }
        return map;
      }).toList();

      await prefs.setString(_localNotificationsKey, jsonEncode(updated));
    } catch (_) {}
  }

  Future<void> _markAllLocalAsRead({Set<String> extraReadIds = const {}}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final readIds = (prefs.getStringList(_readIdsKey) ?? const []).toSet()
        ..addAll(extraReadIds);

      final raw = prefs.getString(_localNotificationsKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final updated = decoded.whereType<Map<String, dynamic>>().map((map) {
            final id = map['id']?.toString();
            if (id != null && id.isNotEmpty) {
              readIds.add(id);
            }
            return {...map, 'is_unread': false};
          }).toList();
          await prefs.setString(_localNotificationsKey, jsonEncode(updated));
        }
      }

      await prefs.setStringList(_readIdsKey, readIds.toList());
    } catch (_) {}
  }
}
