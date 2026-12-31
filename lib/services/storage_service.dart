import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

/// Persists guest requests locally across both Android and Web.
class StorageService {
  static const String _requestsKey = 'hs_saved_requests_v1';

  Future<List<SavedRequest>> loadRequests() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_requestsKey);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SavedRequest.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRequests(List<SavedRequest> requests) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(requests.map((r) => r.toJson()).toList());
      await prefs.setString(_requestsKey, encoded);
    } catch (_) {
      // Ignore storage write failures (e.g. restricted private browsing).
    }
  }
}
