import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/features/home/repository/home_repository.dart';
import 'package:afiawellness/features/home/model/family_member.dart';

class RelativesViewModel extends ChangeNotifier {
  final HomeRepository _repository;

  RelativesViewModel({required HomeRepository repository}) : _repository = repository;

  List<FamilyMember> _members = [];
  bool _loading = true;

  List<FamilyMember> get members => _members;
  bool get loading => _loading;

  void setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void updateMembers(List<FamilyMember> list) {
    _members = list;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
