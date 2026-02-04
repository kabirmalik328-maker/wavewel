import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/components/costom_textfield.dart';
import 'package:afiawellness/core/components/primary_button.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/authentication/view/auth/widget/appbackground.dart';
import 'package:afiawellness/features/authentication/view/auth/widget/check_box.dart';
import 'package:afiawellness/features/authentication/view/auth/widget/social_icon_button.dart';
import 'package:afiawellness/features/authentication/viewmodel/signupviewmodel.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => Signupviewmodel(),
      child: Scaffold(
        body: AppBackground(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 50.h),

                        Text(
                          AppText.createAccountTitle,
                          style: AppTextStyles.screenTitle,
                        ),
                        SizedBox(height: 32.h),

                        const AppTextField(hint: AppText.usernameHint),
                        SizedBox(height: 20.h),

                        const AppTextField(
                          hint: AppText.emailHint,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: 20.h),

                        const PasswordField(),
                        SizedBox(height: 24.h),

                        Consumer<Signupviewmodel>(
                          builder: (context, provider, child) {
                            return CheckboxTextRow(
                              value: provider.kvkkAccepted,
                              onChanged: (v) =>
                                  provider.setKvkkAccepted(v ?? false),
                              text: AppText.kvkk,
                            );
                          },
                        ),
                        SizedBox(height: 8.h),
                        Consumer<Signupviewmodel>(
                          builder: (context, provider, child) {
                            return CheckboxTextRow(
                              value: provider.termsAccepted,
                              onChanged: (v) =>
                                  provider.setTermsAccepted(v ?? false),
                              text: AppText.terms,
                              boldWords: const ['Terms', 'Conditions.'],
                            );
                          },
                        ),
                        SizedBox(height: 24.h),
                        Center(
                          child: PrimaryButton(
                            height: 50,width: 150,
                            text: AppText.signUp,
                            onPressed: () {
                              
                            },
                          ),
                        ),
                        SizedBox(height: 32.h),
                        Center(
                          child: Text(
                            AppText.orContinueWith,
                            style: AppTextStyles.smallSubtitle,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 130),
                          child: Divider(thickness: 0.6.h,color:AppColors.textPrimary,),
                        ),
                        SizedBox(height: 24.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Image(image: AssetImage(AppImages.google)),
                            SocialIconButton(
                              icon: Icon(Icons.apple, size: 30),
                            ),
                            Image(image: AssetImage(AppImages.iphone)),
                            
                          ],
                        ),
                        SizedBox(height: 40.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              AppText.alreadyHaveAccount,
                              style: AppTextStyles.footerText,
                            ),
                            GestureDetector(
                              onTap: () {
                              },
                              child: Text(
                                AppText.signIn,
                                style: AppTextStyles.linkBlue,
                              ),
                            ),
                          ],
                        ),
                          Row(mainAxisAlignment: MainAxisAlignment.end,
                   children: [
                     TextButton(
                        onPressed: () {
                          
                        },
                        child: Text(
                          AppText.continueAsGuest,
                          style: AppTextStyles.guestLink,
                        ),
                      ),
                   ],
                 ),
                
                SizedBox(height: 120.h),
             
                      ],
                    ),
                  ),
                ),

                ],
            ),
          ),
        ),
      ),
    );
  }
}