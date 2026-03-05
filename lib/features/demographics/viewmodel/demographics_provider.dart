import 'package:flutter/foundation.dart';
import 'package:afiawellness/features/demographics/model/demographic_model.dart';
import 'package:afiawellness/features/demographics/services/sahha_demographic_service.dart';

/// Provider for Demographics Screen
class DemographicsProvider with ChangeNotifier {
  String _age = '';
  String _gender = '';
  String _country = '';
  String _birthCountry = '';
  String _ethnicity = '';
  String _occupation = '';
  String _industry = '';
  String _incomeRange = '';
  String _education = '';
  String _relationship = '';
  String _locale = '';
  String _livingArrangement = '';
  String _birthDate = '';
  bool _saving = false;

  String get age => _age;
  String get gender => _gender;
  String get country => _country;
  String get birthCountry => _birthCountry;
  String get ethnicity => _ethnicity;
  String get occupation => _occupation;
  String get industry => _industry;
  String get incomeRange => _incomeRange;
  String get education => _education;
  String get relationship => _relationship;
  String get locale => _locale;
  String get livingArrangement => _livingArrangement;
  String get birthDate => _birthDate;
  bool get saving => _saving;

  void setAge(String value) {
    _age = value;
    notifyListeners();
  }

  void setGender(String value) {
    _gender = value;
    notifyListeners();
  }

  void setCountry(String value) {
    _country = value;
    notifyListeners();
  }

  void setBirthCountry(String value) {
    _birthCountry = value;
    notifyListeners();
  }

  void setEthnicity(String value) {
    _ethnicity = value;
    notifyListeners();
  }

  void setOccupation(String value) {
    _occupation = value;
    notifyListeners();
  }

  void setIndustry(String value) {
    _industry = value;
    notifyListeners();
  }

  void setIncomeRange(String value) {
    _incomeRange = value;
    notifyListeners();
  }

  void setEducation(String value) {
    _education = value;
    notifyListeners();
  }

  void setRelationship(String value) {
    _relationship = value;
    notifyListeners();
  }

  void setLocale(String value) {
    _locale = value;
    notifyListeners();
  }

  void setLivingArrangement(String value) {
    _livingArrangement = value;
    notifyListeners();
  }

  void setBirthDate(String value) {
    _birthDate = value;
    notifyListeners();
  }

  Future<bool> saveDemographic() async {
    _saving = true;
    notifyListeners();

    try {
      final demographic = Demographic(
        age: _age.isNotEmpty ? int.tryParse(_age) : null,
        gender: _gender.isNotEmpty ? _gender : null,
        country: _country.isNotEmpty ? _country : null,
        birthCountry: _birthCountry.isNotEmpty ? _birthCountry : null,
        ethnicity: _ethnicity.isNotEmpty ? _ethnicity : null,
        occupation: _occupation.isNotEmpty ? _occupation : null,
        industry: _industry.isNotEmpty ? _industry : null,
        incomeRange: _incomeRange.isNotEmpty ? _incomeRange : null,
        education: _education.isNotEmpty ? _education : null,
        relationship: _relationship.isNotEmpty ? _relationship : null,
        locale: _locale.isNotEmpty ? _locale : null,
        livingArrangement: _livingArrangement.isNotEmpty ? _livingArrangement : null,
        birthDate: _birthDate.isNotEmpty ? _birthDate : null,
      );

      final success = await SahhaDemographicService.postDemographic(demographic);
      if (kDebugMode) {
        if (success) {
          debugPrint('✅ Demographic saved successfully');
        } else {
          debugPrint('⚠️ Demographic save returned false');
        }
      }
      return success == true;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error saving demographic: $e');
      rethrow; // Re-throw so UI can catch and display the error
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> loadDemographic() async {
    try {
      final demographic = await SahhaDemographicService.getDemographic();
      if (demographic == null) {
        if (kDebugMode) debugPrint('⚠️ No demographic data found');
        return false;
      }

      _age = demographic.age?.toString() ?? '';
      _gender = demographic.gender ?? '';
      _country = demographic.country ?? '';
      _birthCountry = demographic.birthCountry ?? '';
      _ethnicity = demographic.ethnicity ?? '';
      _occupation = demographic.occupation ?? '';
      _industry = demographic.industry ?? '';
      _incomeRange = demographic.incomeRange ?? '';
      _education = demographic.education ?? '';
      _relationship = demographic.relationship ?? '';
      _locale = demographic.locale ?? '';
      _livingArrangement = demographic.livingArrangement ?? '';
      _birthDate = demographic.birthDate ?? '';

      notifyListeners();
      if (kDebugMode) debugPrint('✅ Demographic loaded successfully');
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error loading demographic: $e');
      rethrow; // Re-throw so UI can catch the error
    }
  }

  void clearDemographic() {
    _age = '';
    _gender = '';
    _country = '';
    _birthCountry = '';
    _ethnicity = '';
    _occupation = '';
    _industry = '';
    _incomeRange = '';
    _education = '';
    _relationship = '';
    _locale = '';
    _livingArrangement = '';
    _birthDate = '';
    notifyListeners();
  }
}
