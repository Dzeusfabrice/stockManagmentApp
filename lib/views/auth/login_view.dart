import 'package:basilo_store/widgets/common/header_custum.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../controllers/auth_controller.dart';
import '../../config/routes.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/toast_helper.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../config/theme.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthController _authController = Get.find<AuthController>();
  bool _obscurePassword = true;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final success = await _authController.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        Get.offAllNamed(AppRoutes.dashboard);
      } else {
        final msg =
            _authController.error.value.isNotEmpty
                ? _authController.error.value
                : 'Connexion non réussie';
        ToastHelper.showError(msg);
        debugPrint('Login failed: $msg');
      }
    } catch (e, st) {
      final err = e.toString();
      debugPrint('Unexpected login error: $err');
      debugPrint(st.toString());
      if (!mounted) return;
      ToastHelper.showError('Erreur inattendue : $err');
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
            /// HEADER
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 56.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 36.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Bienvenue sur Basilo Store',
                    style: TextStyle(color: Colors.white70, fontSize: 16.sp),
                  ),
                ],
              ),
            ),

            /// CARD
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                constraints: BoxConstraints(maxHeight: size.height * 0.7),
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(32.r),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Connectez-vous à votre compte !',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.normal),
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          label: 'Nom d\'utilisateur',
                          controller: _usernameController,
                          validator: Validators.username,
                          keyboardType: TextInputType.text,
                          prefixIcon: Icons.person_outline,
                        ),

                        const SizedBox(height: 18),

                        CustomTextField(
                          label: 'Mot de passe',
                          controller: _passwordController,
                          validator: Validators.password,
                          obscureText: _obscurePassword,
                          prefixIcon: Icons.lock_outline,
                          suffixIcon:
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                          onSuffixTap:
                              () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                        ),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed:
                                () => Get.toNamed(AppRoutes.forgotPassword),
                            child: const Text('Mot de passe oublié ?'),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Obx(
                          () => CustomButton(
                            text: 'Se connecter',
                            icon: Icons.login,
                            isLoading: _authController.isLoading.value,
                            onPressed: _handleLogin,
                          ),
                        ),

                        const SizedBox(height: 24),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Pas de compte ? '),
                            TextButton(
                              onPressed: () => Get.toNamed(AppRoutes.register),
                              child: const Text('Créer un compte'),
                            ),
                          ],
                        ),
                        SizedBox(height: 20.h),
                      ],
                    ),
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
