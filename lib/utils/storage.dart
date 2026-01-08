import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/enquiry.dart';

class Storage {
  static const String _keyEnquiries = 'bikedealer_enquiries';
  static const String _keyFollowUps = 'bikedealer_followups';
  static const String _keyLastSync = 'bikedealer_last_sync';
  static const String _keyOfflineQueue = 'bikedealer_offline_queue';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save enquiries
  static Future<void> saveEnquiries(List<Enquiry> enquiries) async {
    if (_prefs == null) await init();
    try {
      final jsonList = enquiries.map((e) => e.toJson()).toList();
      await _prefs!.setString(_keyEnquiries, jsonEncode(jsonList));
      await _prefs!.setString(_keyLastSync, DateTime.now().toIso8601String());
    } catch (e) {
      print('Failed to save enquiries: $e');
    }
  }

  // Load enquiries
  static List<Enquiry>? loadEnquiries() {
    if (_prefs == null) return null;
    try {
      final data = _prefs!.getString(_keyEnquiries);
      if (data == null) return null;
      final jsonList = jsonDecode(data) as List<dynamic>;
      return jsonList.map((json) => Enquiry.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Failed to load enquiries: $e');
      return null;
    }
  }

  // Save follow-ups
  static Future<void> saveFollowUps(List<FollowUp> followUps) async {
    if (_prefs == null) await init();
    try {
      final jsonList = followUps.map((f) => f.toJson()).toList();
      await _prefs!.setString(_keyFollowUps, jsonEncode(jsonList));
    } catch (e) {
      print('Failed to save follow-ups: $e');
    }
  }

  // Load follow-ups
  static List<FollowUp>? loadFollowUps() {
    if (_prefs == null) return null;
    try {
      final data = _prefs!.getString(_keyFollowUps);
      if (data == null) return null;
      final jsonList = jsonDecode(data) as List<dynamic>;
      return jsonList.map((json) => FollowUp.fromJson(json as Map<String, dynamic>)).toList();
    } catch (e) {
      print('Failed to load follow-ups: $e');
      return null;
    }
  }

  // Get last sync time
  static String? getLastSync() {
    if (_prefs == null) return null;
    return _prefs!.getString(_keyLastSync);
  }

  // Queue action for offline processing
  static Future<void> queueOfflineAction(Map<String, dynamic> action) async {
    if (_prefs == null) await init();
    try {
      final queue = getOfflineQueue();
      queue.add({...action, 'timestamp': DateTime.now().toIso8601String()});
      await _prefs!.setString(_keyOfflineQueue, jsonEncode(queue));
    } catch (e) {
      print('Failed to queue offline action: $e');
    }
  }

  // Get offline queue
  static List<Map<String, dynamic>> getOfflineQueue() {
    if (_prefs == null) return [];
    try {
      final data = _prefs!.getString(_keyOfflineQueue);
      if (data == null) return [];
      final jsonList = jsonDecode(data) as List<dynamic>;
      return jsonList.map((json) => json as Map<String, dynamic>).toList();
    } catch (e) {
      print('Failed to get offline queue: $e');
      return [];
    }
  }

  // Clear offline queue
  static Future<void> clearOfflineQueue() async {
    if (_prefs == null) await init();
    await _prefs!.remove(_keyOfflineQueue);
  }

  // Clear all data
  static Future<void> clearAll() async {
    if (_prefs == null) await init();
    await _prefs!.remove(_keyEnquiries);
    await _prefs!.remove(_keyFollowUps);
    await _prefs!.remove(_keyLastSync);
    await _prefs!.remove(_keyOfflineQueue);
  }
}

