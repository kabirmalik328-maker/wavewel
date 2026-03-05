import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'wearables_consent_dialog.dart';

class LinkWearableButton extends StatelessWidget {
  const LinkWearableButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 48,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.wearableButtonGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 14,
              offset: const Offset(0, 10),
              spreadRadius: -6,
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
          onPressed: () async {
            final agreed = await showWearablesConsentDialog(context);
            if (agreed == true && context.mounted) {
              
              await showWearablesSearchingDialog(
                context,
                onSimulateConnected: () {
                  
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppStrings.deviceConnected.tr())),
                  );
                },
              );
            }
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: AppColors.white),
              const SizedBox(width: 8),
              Text(
                AppStrings.linkNewWearable.tr(),
                style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}