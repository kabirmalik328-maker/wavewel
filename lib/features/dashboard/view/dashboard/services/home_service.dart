import 'package:afiawellness/shared/services/sahha_service.dart';

class HomeService {
  Future<void> fetchAndSaveAllSahhaData({
    required String startDate,
    required String endDate,
  }) async {
    await SahhaDataService.fetchAndSaveAll(
      startDate: startDate,
      endDate: endDate,
    );
  }
}
