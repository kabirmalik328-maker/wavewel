// lib/widgets/checkbox_text_row.dart
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class CheckboxTextRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;
  final String text;
  final List<String> boldWords;

  const CheckboxTextRow({
    super.key,
    required this.value,
    required this.onChanged,
    required this.text,
    this.boldWords = const [],
  });

  @override
  Widget build(BuildContext context) {
    final parts = text.split(' ');

    return Row(
    mainAxisAlignment: 
       
        MainAxisAlignment.end,
      
     
      children: [
        Checkbox(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.checkboxFill,
          checkColor: AppColors.checkboxCheck,
          side: const BorderSide(
            color: AppColors.checkboxBorder,
            width: 1.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3),
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.compact,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.checkboxText,
                children: parts.map((word) {
                  final trimmed = word.trim();
                  final shouldBold = boldWords.contains(trimmed);
                  return TextSpan(
                    text: '$word ',
                    style: shouldBold
                        ? const TextStyle(fontWeight: FontWeight.w600)
                        : null,
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}