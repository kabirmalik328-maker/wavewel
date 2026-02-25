import 'dart:convert';

import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/features/sensors/model/sahha_score_model.dart';

class SahhaScoresService {
  /// Fetch scores for given types and date range.
  static Future<List<SahhaScore>> getScores(
    List<SahhaScoreType> types,
    DateTime start,
    DateTime end,
  ) async {
    final dynamic res = await SahhaFlutter.getScores(
      types: types,
      startDateTime: start,
      endDateTime: end,
    );

    if (res == null) return [];

    List<dynamic> arr = [];
    if (res is String) {
      try {
        final decoded = jsonDecode(res);
        if (decoded is List) arr = decoded;
        else if (decoded is Map && decoded['scores'] is List) arr = decoded['scores'];
      } catch (_) {
        return [];
      }
    } else if (res is List) {
      arr = res as List<dynamic>;
    } else if (res is Map && res['scores'] is List) {
      arr = res['scores'] as List<dynamic>;
    }

    final out = <SahhaScore>[];
    for (final item in arr) {
      try {
        final map = item is String ? jsonDecode(item) as Map<String, dynamic> : Map<String, dynamic>.from(item as Map);
        out.add(SahhaScore.fromJson(map));
      } catch (_) {}
    }
    return out;
  }
}
