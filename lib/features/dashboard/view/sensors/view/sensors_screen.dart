import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/sensors/viewmodel/sensors_viewmodel.dart';

class SensorsPage extends StatelessWidget {
  const SensorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SensorsProvider(),
      child: Consumer<SensorsProvider>(
        builder: (context, model, _) {
          return Scaffold(
            appBar: AppBar(title: Text(AppStrings.sensors.tr())),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(AppStrings.chooseSensorsToEnable.tr()),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: model.selected.keys.map((s) {
                        return CheckboxListTile(
                          title: Text(s.name),
                          value: model.selected[s],
                          onChanged: (v) => model.toggleSensor(s, v),
                        );
                      }).toList(),
                    ),
                  ),
                  if (model.lastStatus != null) ...[
                    Text(
                      '${AppStrings.lastStatus.tr()}: ${model.lastStatus!.name}',
                    ),
                    const SizedBox(height: 8),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: model.loading
                              ? null
                              : () async {
                                  if (model.selected.entries
                                      .where((e) => e.value)
                                      .isEmpty) {
                                    NotificationService.show(
                                      context,
                                      AppStrings.selectAtLeastOneSensor.tr(),
                                    );
                                    return;
                                  }
                                  NotificationService.show(
                                    context,
                                    AppStrings.selectAtLeastOneSensor.tr(),
                                  );
                                  try {
                                    await model.checkStatus();
                                  } catch (e) {
                                    if (context.mounted) {
                                      NotificationService.show(
                                        context,
                                        '${AppStrings.errorOccurred.tr()}: $e',
                                      );
                                    }
                                  }
                                },
                          child: model.loading
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(AppStrings.checkStatus.tr()),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: model.loading
                              ? null
                              : () async {
                                  if (model.selected.entries
                                      .where((e) => e.value)
                                      .isEmpty) {
                                    NotificationService.show(
                                      context,
                                      AppStrings.selectAtLeastOneSensor.tr(),
                                    );
                                    return;
                                  }
                                  NotificationService.show(
                                    context,
                                    AppStrings.selectAtLeastOneSensor.tr(),
                                  );
                                  try {
                                    await model.enableSensors();
                                    if (model.lastStatus ==
                                        SahhaSensorStatus.enabled) {
                                      if (context.mounted) {
                                        NotificationService.show(
                                          context,
                                          'Live sync started after sensor enable',
                                        );
                                      }
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      NotificationService.show(
                                        context,
                                        '${AppStrings.enableFailed.tr()}: $e',
                                      );
                                    }
                                  }
                                },
                          child: Text(AppStrings.enableSensors.tr()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      try {
                        await model.openSettings();
                      } catch (e) {
                        if (context.mounted) {
                          NotificationService.show(
                            context,
                            '${AppStrings.openSettingsFailed.tr()}: $e',
                          );
                        }
                      }
                    },
                    child: Text(AppStrings.openAppSettings.tr()),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => context.push(AppRoutes.webhooks),
                    icon: const Icon(Icons.webhook),
                    label: Text(AppStrings.viewWebhookEvents.tr()),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
          );
        },
      ),
    );
  }
}

