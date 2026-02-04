// lib/widgets/terms_privacy_text.dart
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_text.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class TermsPrivacyText extends StatelessWidget {
  const TermsPrivacyText({super.key});

  @override
  Widget build(BuildContext context) {
    
   return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
Text(AppText.agreementPrefix,style:AppTextStyles.agreementLine ,),
Text(AppText.agreementTerms,style: AppTextStyles.agreement1Line,),
Text(AppText.agreementAnd,style:AppTextStyles.agreementLine ,),
Text(AppText.agreementPrivacy,style: AppTextStyles.agreement1Line,),



   ],);

  }
}