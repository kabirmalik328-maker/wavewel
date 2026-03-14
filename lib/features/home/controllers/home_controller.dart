import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:afiawellness/features/home/viewmodel/home_viewmodel.dart';
import 'package:afiawellness/features/home/repository/home_repository.dart';
import 'package:afiawellness/features/home/services/home_service.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/services/sahha_stats_service.dart';
import 'package:afiawellness/features/home/model/activity_metric.dart';

class HomeController {
  final BuildContext context;
  final HomeViewModel viewModel;
  final HomeRepository repository;
  final HomeService service;

  HomeController({
    required this.context,
    required this.viewModel,
    required this.repository,
    required this.service,
  });

  Future<void> initialize() async {
    await checkSahhaTables();
    await loadData();
  }

  Future<void> checkSahhaTables() async {
    final missing = await repository.checkSahhaTablesExist();
    viewModel.setSahhaMissing(missing);
  }

  Future<void> loadData() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    final members = await repository.fetchFamilyMembers();
    viewModel.updateFamilyMembers(members);

    await _loadSahhaData(user.id);
  }

  Future<void> _loadSahhaData(String userId) async {
    final scores = await repository.fetchSahhaScores(userId);
    // Logic to process scores and update viewModel...
    // Simplified for brevity in this example, normally you'd map these to the ViewModel state
    
    final biomarkers = await repository.fetchSahhaBiomarkers(userId);
    // Logic to process biomarkers and update viewModel...

    // Fallback to local stats if needed
    if (biomarkers.isEmpty) {
      await _loadLocalStats();
    }
  }

  Future<void> _loadLocalStats() async {
    final statsMap = await SahhaStatsService.getTodaysStats();
    // Logic to update viewModel with local stats
  }

  Future<void> handleFetchHealthData() async {
    if (SupabaseService.currentUser == null) {
      NotificationService.show(context, AppStrings.pleaseSignInFirst.tr());
      return;
    }

    viewModel.setFetchingSahha(true);
    try {
      final end = DateTime.now();
      final start = end.subtract(const Duration(days: 6));
      String fmt(DateTime dt) => dt.toIso8601String().split('T')[0];

      await service.fetchAndSaveAllSahhaData(
        startDate: fmt(start),
        endDate: fmt(end),
      );

      await loadData();

      if (context.mounted) {
        NotificationService.show(context, AppStrings.healthDataFetchedLoaded.tr());
      }
    } catch (e) {
      if (context.mounted) {
        NotificationService.show(context, AppStrings.failedToFetchData.tr(args: [e.toString()]));
      }
    } finally {
      viewModel.setFetchingSahha(false);
    }
  }

  Future<void> handleCopySql(String sql) async {
    await Clipboard.setData(ClipboardData(text: sql));
    if (context.mounted) {
      NotificationService.show(context, AppStrings.sqlCopiedMessage.tr());
    }
  }
}
