import 'dart:convert';

import 'package:hive/hive.dart';

class LocalStore {
  static const String conversationsBox = 'conversations';
  static const String messagesBoxPrefix = 'messages_';
  static const String usersBox = 'users';

  static Future<void> registerAdapters() async {}

  Future<Box> _openBox(String name) => Hive.openBox(name);

  Future<void> cacheConversations(List<Map<String, dynamic>> items) async {
    final box = await _openBox(conversationsBox);
    await box.put('list', jsonEncode(items));
  }

  Future<List<Map<String, dynamic>>> getConversations() async {
    final box = await _openBox(conversationsBox);
    final raw = box.get('list');
    if (raw is String) {
      final list = (jsonDecode(raw) as List)
          .cast<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      return list;
    }
    return [];
  }

  Future<void> cacheMessages(
    String cid,
    List<Map<String, dynamic>> items, {
    bool replace = false,
  }) async {
    final box = await _openBox('$messagesBoxPrefix$cid');
    if (replace) {
      await box.clear();
    }
    for (final m in items) {
      await box.put(m['id'], jsonEncode(m));
    }
  }

  Future<List<Map<String, dynamic>>> getMessages(
    String cid, {
    int limit = 50,
    String? beforeId,
  }) async {
    final box = await _openBox('$messagesBoxPrefix$cid');
    final all = box.values
        .cast<String>()
        .map((s) => Map<String, dynamic>.from(jsonDecode(s)))
        .toList();
    all.sort(
      (a, b) => (b['createdAt'] as String).compareTo(a['createdAt'] as String),
    );
    if (beforeId != null) {
      final idx = all.indexWhere((e) => e['id'] == beforeId);
      final start = idx < 0 ? 0 : idx + 1;
      return all.skip(start).take(limit).toList();
    }
    return all.take(limit).toList();
  }
}
