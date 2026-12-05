import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'models/user.dart';

class ApiService {
  /// Loads `assets/data/test_json.json` and returns the user with [id].
  /// Asset may be a single object or an array of objects; this will handle both.
  static Future<User> fetchUserFromAsset({int id = 1}) async {
    final String response = await rootBundle.loadString(
      'assets/data/test_json.json',
    );

    final dynamic decoded = json.decode(response);

    Map<String, dynamic>? dataMap;

    if (decoded is List) {
      for (final item in decoded) {
        if (item is Map) {
          final rawId = item['id'];
          final int itemId = rawId is int
              ? rawId
              : int.tryParse(rawId?.toString() ?? '') ?? 0;
          if (itemId == id) {
            dataMap = Map<String, dynamic>.from(item);
            break;
          }
        }
      }
      // fallback to first item if not found
      if (dataMap == null && decoded.isNotEmpty) {
        final first = decoded.first;
        if (first is Map) dataMap = Map<String, dynamic>.from(first);
      }
    } else if (decoded is Map) {
      dataMap = Map<String, dynamic>.from(decoded);
    } else {
      throw Exception('Unexpected JSON format in assets/data/test_json.json');
    }

    if (dataMap == null || dataMap.isEmpty) {
      throw Exception('No user data found in asset');
    }

    return User.fromJson(dataMap);
  }

  /// Loads `assets/data/test_json.json` and returns all users found.
  static Future<List<User>> fetchUsersFromAsset() async {
    final String response = await rootBundle.loadString(
      'assets/data/test_json.json',
    );

    final dynamic decoded = json.decode(response);

    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((m) => User.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    }

    if (decoded is Map) {
      return [User.fromJson(Map<String, dynamic>.from(decoded))];
    }

    throw Exception('Unexpected JSON format in assets/data/test_json.json');
  }
}
