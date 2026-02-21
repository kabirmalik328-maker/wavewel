import 'package:flutter/foundation.dart';

class OnboardingProvider extends ChangeNotifier {
  int _currentPage = 0;
  
  int get currentPage => _currentPage;
  
  void setPage(int page) {
    _currentPage = page;
    notifyListeners();
  }
  
  void nextPage() {
    _currentPage++;
    notifyListeners();
  }
  
  void previousPage() {
    if (_currentPage > 0) {
      _currentPage--;
      notifyListeners();
    }
  }
}
