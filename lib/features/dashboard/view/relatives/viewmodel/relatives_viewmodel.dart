import 'package:flutter/foundation.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';

class RelativesViewModel extends ChangeNotifier {
  RelativesViewModel();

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
}

