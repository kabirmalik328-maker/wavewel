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
          gradient: const LinearGradient(
            colors: [Color(0xFF20C182), Color(0xFF2A79FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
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
              // Next step: searching dialog
              await showWearablesSearchingDialog(
                context,
                onSimulateConnected: () {
                  // TODO: yahan aap apni provider/list update kar sakte ho
                  // demo action
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Device connected (simulated)!')),
                  );
                },
              );
            }
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Link New Wearable',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}