import 'package:flutter_test/flutter_test.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/shared/services/sahha_stats_service.dart';
import 'package:afiawellness/features/dashboard/view/stats/model/sahha_stat_model.dart';

void main() {
  setUp(() {
    SahhaStatsService.authCheck = () async => true;
    SahhaStatsService.statsFetcher =
        ({
          required SahhaSensor sensor,
          required DateTime startDateTime,
          required DateTime endDateTime,
        }) async => '[]';
  });

  tearDown(() {
    SahhaStatsService.authCheck = SahhaDataService.isAuthenticated;
    SahhaStatsService.statsFetcher = SahhaFlutter.getStats;
  });

  test('parseStatsFromResponse handles map with stats list', () {
    final response = {
      'stats': [
        {
          'id': '1',
          'type': 'steps',
          'value': 1000,
          'unit': 'count',
          'startDateTime': '2026-03-31T00:00:00Z',
          'endDateTime': '2026-03-31T00:01:00Z',
          'sources': ['Health Connect'],
        },
      ],
    };

    final stats = SahhaStatsService.parseStatsFromResponse(response);

    expect(stats.length, 1);
    expect(stats.first, isA<SahhaStat>());
    expect(stats.first.type, 'steps');
    expect(stats.first.value, 1000);
  });

  test(
    'getStats adjusts equal range and performs debug 24h fallback when empty',
    () async {
      var callCount = 0;
      final now = DateTime.utc(2026, 3, 31, 12, 0, 0);

      SahhaStatsService.statsFetcher =
          ({
            required SahhaSensor sensor,
            required DateTime startDateTime,
            required DateTime endDateTime,
          }) async {
            callCount += 1;
            // first call with normalized range; second fallback uses 24h
            return '[]';
          };

      // Should not throw; should return empty list
      final result = await SahhaStatsService.getStats(
        SahhaSensor.steps,
        now,
        now,
      );

      expect(result, isEmpty);
      expect(callCount, 2);
    },
  );

  test('getStats returns parsed list on successful fetch', () async {
    final sampleJson =
        '[{"id":"1","type":"steps","value":200,"unit":"count","startDateTime":"2026-03-31T00:00:00Z","endDateTime":"2026-03-31T00:05:00Z","sources":["Health Connect"]}]';
    SahhaStatsService.statsFetcher =
        ({
          required SahhaSensor sensor,
          required DateTime startDateTime,
          required DateTime endDateTime,
        }) async {
          return sampleJson;
        };

    final result = await SahhaStatsService.getStats(
      SahhaSensor.steps,
      DateTime.utc(2026, 3, 31, 0, 0, 0),
      DateTime.utc(2026, 3, 31, 1, 0, 0),
    );

    expect(result, isNotEmpty);
    expect(result.first.type, 'steps');
    expect(result.first.value, 200);
  });
}
