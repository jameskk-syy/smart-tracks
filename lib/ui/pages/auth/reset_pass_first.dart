import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/auth/bloc/auth_bloc.dart';
import 'package:nusuf/ui/pages/dashboard.dart';

class ResetPasswordFirstTime extends StatefulWidget {
  const ResetPasswordFirstTime({super.key});

  @override
  State<ResetPasswordFirstTime> createState() => _ResetPasswordFirstTimeState();
}

class _ResetPasswordFirstTimeState extends State<ResetPasswordFirstTime> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController previousPasswordController =
      TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final AuthBloc _authBloc = AuthBloc();
  bool isLoading = false;

  bool obscurePreviousPassword = true;
  bool obscureNewPassword = true;

  static const primaryColor = Color(0xFFB40001);

  void _submitResetForm() {
    if (formKey.currentState!.validate()) {
      setState(() => isLoading = true);

      final email = emailController.text.trim();
      final oldPass = previousPasswordController.text.trim();
      final newPass = newPasswordController.text.trim();

      _authBloc.add(
        AuthResetPassword(
          email: email,
          previousPassword: oldPass,
          password: newPass,
        ),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    previousPasswordController.dispose();
    newPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<AuthBloc, AuthState>(
        bloc: _authBloc,
        listenWhen: (previous, current) => current is AuthActionState,
        buildWhen: (previous, current) => current is! AuthActionState,
        listener: (context, state) {
          if (state is AuthResetSuccessState) {
            setState(() => isLoading = false);
            IconSnackBar.show(
              context,
              snackBarType: SnackBarType.success,
              label: state.message,
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => DashboardPage()),
            );
          } else if (state is AuthErrorState) {
            setState(() => isLoading = false);
            IconSnackBar.show(
              context,
              snackBarType: SnackBarType.fail,
              label: state.message,
            );
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: IntrinsicHeight(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/images/nusuf.png',
                                        width: 185,
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'OFFICE OF THE PRIME MINISTER',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: primaryColor,
                                          letterSpacing: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 70),
                                      const Text(
                                        'Welcome to NUSAF 4',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: primaryColor,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      const Text(
                                        'Reset your password to continue',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                        ),
                                      ),
                                      const SizedBox(height: 30),

                                      Form(
                                        key: formKey,
                                        child: Column(
                                          children: [
                                            // Email
                                            TextFormField(
                                              controller: emailController,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                              decoration: const InputDecoration(
                                                labelText: 'Enter email or phone number',
                                                border: OutlineInputBorder(),
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please enter your email or phone number';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 16),

                                            // Previous Password
                                            TextFormField(
                                              controller:
                                                  previousPasswordController,
                                              obscureText:
                                                  obscurePreviousPassword,
                                              decoration: InputDecoration(
                                                labelText: 'Previous Password',
                                                border:
                                                    const OutlineInputBorder(),
                                                suffixIcon: IconButton(
                                                  icon: Icon(
                                                    obscurePreviousPassword
                                                        ? Icons.visibility_off
                                                        : Icons.visibility,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      obscurePreviousPassword =
                                                          !obscurePreviousPassword;
                                                    });
                                                  },
                                                ),
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Enter previous password';
                                                }
                                                return null;
                                              },
                                            ),
                                            const SizedBox(height: 16),

                                            // New Password
                                            TextFormField(
                                              controller: newPasswordController,
                                              obscureText: obscureNewPassword,
                                              decoration: InputDecoration(
                                                labelText: 'New Password',
                                                border:
                                                    const OutlineInputBorder(),
                                                suffixIcon: IconButton(
                                                  icon: Icon(
                                                    obscureNewPassword
                                                        ? Icons.visibility_off
                                                        : Icons.visibility,
                                                  ),
                                                  onPressed: () {
                                                    setState(() {
                                                      obscureNewPassword =
                                                          !obscureNewPassword;
                                                    });
                                                  },
                                                ),
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Enter new password';
                                                }
                                                return null;
                                              },
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(height: 24),

                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton(
                                          onPressed: _submitResetForm,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: primaryColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: const [
                                              Text(
                                                'Reset Password',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              Icon(
                                                Icons.arrow_forward,
                                                color: Colors.white,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Blur Loading Overlay
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.3),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                      child: const Center(
                        child: CircularProgressIndicator(color: primaryColor),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
