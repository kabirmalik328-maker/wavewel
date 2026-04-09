import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/services/home_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/sahha_auth_required_dialog.dart';
import 'package:afiawellness/shared/services/sahha_sensors_service.dart';

class HomeController {
  final BuildContext context;
  final HomeProvider viewModel;
  final HomeService service;

  HomeController({
    required this.context,
    required this.viewModel,
    required this.service,
  });

  Future<void> initialize() async {
    await viewModel.initialize();
    await _maybeShowSahhaPermissionDialog();
  }

  Future<void> _maybeShowSahhaPermissionDialog() async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'sahha_permission_dialog_shown';
    if (prefs.getBool(key) == true) return;

    final needsSetup = await SahhaSensorsService.needsHealthConnectSetup(
      SahhaSensorsService.trackedSensors,
    );

    if (!needsSetup) return;

    if (context.mounted) {
      await showSahhaAuthRequiredDialog(context);
      await prefs.setBool(key, true);
    }
  }

  Future<void> checkSahhaTables() async {
    await viewModel.checkSahhaTables();
  }

  Future<void> loadData() async {
    await viewModel.refreshData();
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

      await viewModel.loadSahhaData();

      if (context.mounted) {
        NotificationService.show(
          context,
          AppStrings.healthDataFetchedLoaded.tr(),
        );
      }
    } catch (e) {
      if (context.mounted) {
        NotificationService.show(
          context,
          AppStrings.failedToFetchData.tr(args: [e.toString()]),
        );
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

