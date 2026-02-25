import 'dart:convert';

class Demographic {
  final int? age;
  final String? gender;
  final String? country;
  final String? birthCountry;
  final String? birthDate;
  final String? ethnicity;
  final String? occupation;
  final String? industry;
  final String? incomeRange;
  final String? education;
  final String? relationship;
  final String? locale;
  final String? livingArrangement;

  Demographic({
    this.age,
    this.gender,
    this.country,
    this.birthCountry,
    this.birthDate,
    this.ethnicity,
    this.occupation,
    this.industry,
    this.incomeRange,
    this.education,
    this.relationship,
    this.locale,
    this.livingArrangement,
  });

  factory Demographic.fromJson(Map<String, dynamic> json) => Demographic(
        age: json['age'] is int ? json['age'] as int : (json['age'] != null ? int.tryParse(json['age'].toString()) : null),
        gender: json['gender']?.toString(),
        country: json['country']?.toString(),
        birthCountry: json['birthCountry']?.toString(),
        birthDate: json['birthDate']?.toString(),
        ethnicity: json['ethnicity']?.toString(),
        occupation: json['occupation']?.toString(),
        industry: json['industry']?.toString(),
        incomeRange: json['incomeRange']?.toString(),
        education: json['education']?.toString(),
        relationship: json['relationship']?.toString(),
        locale: json['locale']?.toString(),
        livingArrangement: json['livingArrangement']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        if (age != null) 'age': age,
        if (gender != null) 'gender': gender,
        if (country != null) 'country': country,
        if (birthCountry != null) 'birthCountry': birthCountry,
        if (birthDate != null) 'birthDate': birthDate,
        if (ethnicity != null) 'ethnicity': ethnicity,
        if (occupation != null) 'occupation': occupation,
        if (industry != null) 'industry': industry,
        if (incomeRange != null) 'incomeRange': incomeRange,
        if (education != null) 'education': education,
        if (relationship != null) 'relationship': relationship,
        if (locale != null) 'locale': locale,
        if (livingArrangement != null) 'livingArrangement': livingArrangement,
      };

  String toJsonString() => jsonEncode(toJson());

  static bool isValidAge(int? a) => a != null && a >= 1 && a <= 99;

  static bool isValidBirthDate(String? date) {
    if (date == null) return false;
    final reg = RegExp(r'^\d{4}-\d{2}-\d{2}\$');
    if (!reg.hasMatch(date)) return false;
    try {
      final parts = date.split('-');
      final y = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final d = int.parse(parts[2]);
      final dt = DateTime(y, m, d);
      return dt.year == y && dt.month == m && dt.day == d;
    } catch (_) {
      return false;
    }
  }
}
