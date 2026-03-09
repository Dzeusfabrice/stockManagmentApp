import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/auth_controller.dart';
import '../../core/utils/validators.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../config/theme.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/header_custum.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  final AuthController _authController = Get.find<AuthController>();

  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _authController.resetPassword(
      _emailController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      setState(() => _emailSent = true);
      ToastHelper.showInfo('Un email de réinitialisation a été envoyé');
    } else if (_authController.error.value.isNotEmpty) {
      ToastHelper.showError(_authController.error.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColor,
      body: TechHeaderBackground(
        child: Stack(
          children: [
            /// HEADER (Back Button + Title)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 48.h),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: Icon(Icons.arrow_back, color: Colors.white, size: 24.sp),
                  ),
                  Text(
                    'Réinitialisation',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            /// CARD (Bottom form)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: size.height * 0.75,
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),
                      
                      /// ICON
                      Container(
                        padding: EdgeInsets.all(22.w),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _emailSent
                              ? Icons.mark_email_read_rounded
                              : Icons.lock_reset_rounded,
                          size: 64.sp,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),

                      SizedBox(height: 32.h),

                      /// TITLE & SUBTITLE
                      Text(
                        _emailSent ? 'Email envoyé' : 'Mot de passe oublié',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              fontSize: 24.sp,
                            ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        _emailSent
                            ? 'Vérifiez votre boîte de réception et suivez les instructions pour réinitialiser votre mot de passe.'
                            : 'Entrez votre adresse email et nous vous enverrons un lien de réinitialisation.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).hintColor,
                              fontSize: 14.sp,
                            ),
                      ),

                      SizedBox(height: 40.h),

                      /// FORM OR SUCCESS MESSAGE
                      !_emailSent
                          ? Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  CustomTextField(
                                    label: 'Adresse email',
                                    controller: _emailController,
                                    validator: Validators.email,
                                    keyboardType: TextInputType.emailAddress,
                                    prefixIcon: Icons.email_outlined,
                                  ),
                                  SizedBox(height: 32.h),
                                  Obx(
                                    () => CustomButton(
                                      text: 'Envoyer le lien',
                                      onPressed: _handleResetPassword,
                                      isLoading: _authController.isLoading.value,
                                      icon: Icons.send_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 48.sp,
                                  color: Colors.green.shade400,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'Si vous ne voyez pas l’email, vérifiez vos spams.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Theme.of(context).hintColor,
                                    fontSize: 14.sp,
                                  ),
                                ),
                                SizedBox(height: 24.h),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      _emailSent = false;
                                      _emailController.clear();
                                    });
                                  },
                                  child: Text(
                                    'Renvoyer l’email',
                                    style: TextStyle(fontSize: 14.sp),
                                  ),
                                ),
                              ],
                            ),
                            
                      SizedBox(height: 20.h),
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text(
                          'Retour à la connexion',
                          style: TextStyle(fontSize: 14.sp),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}