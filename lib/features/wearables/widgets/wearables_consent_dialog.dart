import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

Future<bool?> showWearablesConsentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: AppColors.black.withOpacity(0.55),
    builder: (_) => const _WearablesConsentDialog(),
  );
}

class _WearablesConsentDialog extends StatelessWidget {
  const _WearablesConsentDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.wearableDialogBg,
          borderRadius: BorderRadius.circular(28),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              
              Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 10, 14),
                color: AppColors.wearableDialogBg,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShieldIcon(),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Wearable Devices\nIntegration and Data\nTransfer',
                        style: TextStyle(
                          fontSize: 20,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.wearableTitle,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context, false),
                      icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    )
                  ],
                ),
              ),

              
              Container(
                color: AppColors.white,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 420),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: const _ConsentBody(),
                  ),
                ),
              ),

              
              Container(
                color: AppColors.white,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: _OutlinedPillButton(
                        text: AppStrings.cancel.tr(),
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _GradientPillButton(
                        text: 'Agree',
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShieldIcon extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: AppColors.wearableButtonGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.14),
            blurRadius: 16,
            offset: const Offset(0, 10),
            spreadRadius: -10,
          )
        ],
      ),
      child: const Icon(Icons.shield_outlined, color: AppColors.white, size: 28),
    );
  }
}

class _ConsentBody extends StatelessWidget {
  const _ConsentBody();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Scope of Consent'),
        const SizedBox(height: 8),
        _para(
          'I acknowledge and consent to linking my wearable devices to the Afia application and '
          'transferring the generated data for collection and processing within Afia services, '
          'in accordance with the Personal Data Protection Law (PDPL) and NDMO regulations.',
        ),
        const SizedBox(height: 14),

        _sectionTitle('Controller & Processor'),
        const SizedBox(height: 8),
        _bullet('Afia acts as the Data Controller determining the purposes and means of processing.'),
        _bullet('Data transfer is conducted through a Data Processor acting solely on behalf of Afia.'),
        const SizedBox(height: 14),

        _sectionTitle('Cross-Border Data Transfer'),
        const SizedBox(height: 8),
        _bullet('In compliance with PDPL and NDMO-approved controls.'),
        _bullet('Limited strictly to the minimum necessary to deliver Afia services.'),
        _bullet('Without compromising data sovereignty or data subject rights.'),
        const SizedBox(height: 14),

        _sectionTitle('Processor Restrictions'),
        const SizedBox(height: 8),
        _bullet('Is not permitted to retain data beyond the legal purpose of transfer.'),
        _bullet('Must delete the data immediately after completing the required transfer.'),
        _bullet('Is prohibited from using, retaining, or sharing the data for any other purpose.'),
        const SizedBox(height: 14),

        _sectionTitle('Legal Basis'),
        const SizedBox(height: 8),
        _para(
          'This consent constitutes explicit authorization under PDPL for data transfer and processing, '
          'without prejudice to the data subject\'s right to withdraw consent at any time.',
        ),
        const SizedBox(height: 16),

        
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: AppColors.wearableHighlightBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.wearableHighlightBorder, width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explicit Consent:',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.wearableTitle,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'I agree to connect my wearable devices and transfer their data as described above.',
                style: TextStyle(
                  color: AppColors.wearableParaDark,
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 18,
        color: AppColors.wearableDarkTitle,
      ),
    );
  }

  Widget _para(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        height: 1.5,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 7),
            child: Icon(Icons.circle, size: 6, color: AppColors.wearableBtnGradientStart),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlinedPillButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const _OutlinedPillButton({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFCBD5E1), width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF111827)),
        ),
      ),
    );
  }
}

class _GradientPillButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const _GradientPillButton({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFF20C182), Color(0xFF2A79FF)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.14),
              blurRadius: 18,
              offset: const Offset(0, 12),
              spreadRadius: -10,
            )
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
        ),
      ),
    );
  }
}
Future<void> showWearablesSearchingDialog(
  BuildContext context, {
  required VoidCallback onSimulateConnected,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withOpacity(0.55),
    builder: (_) => _SearchingDialog(onSimulateConnected: onSimulateConnected),
  );
}

class _SearchingDialog extends StatelessWidget {
  final VoidCallback onSimulateConnected;
  const _SearchingDialog({required this.onSimulateConnected});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.wearableSearchingBg,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                    decoration: BoxDecoration(
                      color: AppColors.wearableHighlightBg,
                      borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 12),
                          spreadRadius: -12,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.watch, color: AppColors.wearableBtnGradientStart, size: 30),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Searching for devices...',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF111827)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Make sure Bluetooth is enabled on\nyour wearable',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF6B7280), height: 1.35),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(colors: [Color(0xFF20C182), Color(0xFF2A79FF)]),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    onSimulateConnected();
                  },
                  child: const Text(
                    'Simulate Connection',
                    style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF2F6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  elevation: 0,
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  AppStrings.cancel.tr(),
                  style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}