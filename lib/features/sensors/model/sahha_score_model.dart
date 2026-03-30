class SahhaScoreFactor {
  final String id;
  final String name;
  final double value;
  final double? goal;
  final double score;
  final String state;
  final String unit;

  SahhaScoreFactor({
    required this.id,
    required this.name,
    required this.value,
    required this.goal,
    required this.score,
    required this.state,
    required this.unit,
  });

  factory SahhaScoreFactor.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    return SahhaScoreFactor(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      value: parseDouble(json['value']),
      goal: json['goal'] != null ? parseDouble(json['goal']) : null,
      score: parseDouble(json['score']),
      state: json['state']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
    );
  }
}

class SahhaScore {
  final String id;
  final String type;
  final String state;
  final double score;
  final DateTime scoreDateTime;
  final DateTime createdAtUtc;
  final int? version;
  final List<String> dataSources;
  final List<SahhaScoreFactor> factors;

  SahhaScore({
    required this.id,
    required this.type,
    required this.state,
    required this.score,
    required this.scoreDateTime,
    required this.createdAtUtc,
    required this.version,
    required this.dataSources,
    required this.factors,
  });

  factory SahhaScore.fromJson(Map<String, dynamic> json) {
    DateTime parseDt(dynamic v) {
      if (v == null) return DateTime.fromMillisecondsSinceEpoch(0);
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return DateTime.fromMillisecondsSinceEpoch(0);
      }
    }

    double parseDouble(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0.0;
    }

    List<String> parseSources(dynamic v) {
      if (v == null) return <String>[];
      if (v is List) return v.map((e) => e.toString()).toList();
      return [v.toString()];
    }

    List<SahhaScoreFactor> parseFactors(dynamic v) {
      if (v == null) return <SahhaScoreFactor>[];
      final out = <SahhaScoreFactor>[];
      if (v is List) {
        for (final item in v) {
          try {
            final map = item is Map
                ? Map<String, dynamic>.from(item)
                : (item is String ? <String, dynamic>{} : <String, dynamic>{});
            out.add(SahhaScoreFactor.fromJson(map));
          } catch (_) {}
        }
      }
      return out;
    }

    return SahhaScore(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      score: parseDouble(json['score'] ?? json['value']),
      scoreDateTime: parseDt(json['scoreDateTime']),
      createdAtUtc: parseDt(json['createdAtUtc']),
      version: json['version'] != null
          ? int.tryParse(json['version'].toString())
          : null,
      dataSources: parseSources(json['dataSources']),
      factors: parseFactors(json['factors']),
    );
  }
}
