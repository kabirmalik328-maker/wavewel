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
import 'package:afiawellness/features/authentication/view/auth/widget/checkbox2.dart';
import 'package:afiawellness/features/authentication/view/auth/widget/social_icon_button.dart';
import 'package:afiawellness/features/authentication/view/auth/widget/term_policy_text.dart';
import 'package:afiawellness/features/authentication/viewmodel/signupviewmodel.dart';

class Login extends StatelessWidget {
  const Login({super.key});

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
                          AppText.loginToYourAccount,
                          style: AppTextStyles.screenTitle,
                        ),
                        SizedBox(height: 32.h),

                        const AppTextField(hint: AppText.usernameEmail),
                        SizedBox(height: 20.h),

                        

                        const PasswordField(),
                       
                        SizedBox(height: 8.h),
                        Consumer<Signupviewmodel>(
                          builder: (context, provider, child) {
                            return Checkbox2(
                              value: provider.termsAccepted,
                              onChanged: (v) =>
                                  provider.setTermsAccepted(v ?? false),
                              text: AppText.rememberMe, 
                            );
                          },
                        ),
                        SizedBox(height: 24.h),
                        Center(
                          child: PrimaryButton(
                            height: 50,width: 150,
                            text: AppText.signIn,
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
                              AppText.donthaveanaccount,
                              style: AppTextStyles.footerText,
                            ),
                            GestureDetector(
                              onTap: () {
                              },
                              child: Text(
                                AppText.signUp,
                                style: AppTextStyles.linkBlue,
                              ),
                            ),
                          ],
                        ),
                SizedBox(height: 20.h),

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
                SizedBox(height: 20.h),
                
                 TermsPrivacyText(),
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