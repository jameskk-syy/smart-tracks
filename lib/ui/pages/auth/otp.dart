import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:nusuf/domain/apis/UserLocalData/user_local_data.dart';
import 'package:nusuf/domain/bloc/auth/bloc/auth_bloc.dart';
import 'package:nusuf/ui/pages/auth/reset_pass_first.dart';
import 'package:nusuf/ui/pages/dashboard.dart';
import 'package:pinput/pinput.dart';

class OTPPage extends StatefulWidget {
  const OTPPage({super.key});

  @override
  State<OTPPage> createState() => _OTPPageState();
}

class _OTPPageState extends State<OTPPage> {
  final TextEditingController _otpController = TextEditingController();
  final focusNode = FocusNode();
  final formKey = GlobalKey<FormState>();
  bool isLoading = false;
  final AuthBloc _authBloc = AuthBloc();
  static const primaryColor = Color(0xFFB40001);

  void _submitOTP() {
    // You can handle OTP submission logic here if needed
  }

  void _submitOTPs() {
    setState(() => isLoading = true);
    // Navigator.push(context, MaterialPageRoute(builder: (context2)=> DashboardPage()));
    _authBloc.add(AuthVerifyOtpEvent(otp: _otpController.text.trim()));
  }

  @override
  void dispose() {
    _otpController.dispose();
    focusNode.dispose();
    super.dispose();
  }

  Future<bool> checkLoginStatus() async {
    final loginResponse = await LoginStorageService.getLoginResponse();
    return loginResponse?.entity.firstLogin == 1;
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 20,
        color: Colors.black,
        fontWeight: FontWeight.bold,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(10),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<AuthBloc, AuthState>(
        bloc: _authBloc,
        listenWhen: (previous, current) => current is AuthActionState,
        buildWhen: (previous, current) => current is! AuthActionState,
        listener: (context, state) async {
          if (state is AuthOtpVerification) {
            setState(() => isLoading = false);
            if (await checkLoginStatus()) {
              IconSnackBar.show(
                context,
                snackBarType: SnackBarType.success,
                label: state.message,
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => ResetPasswordFirstTime(),
                ),
              );
            } else {
              IconSnackBar.show(
                context,
                snackBarType: SnackBarType.success,
                label: state.message,
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => DashboardPage()),
              );
            }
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
                                // Logo section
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
                                    ],
                                  ),
                                ),

                                // OTP section
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 20),
                                    const Text(
                                      'Welcome to NUSAF 4',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: primaryColor,
                                      ),
                                    ),
                                    const Text(
                                      'Enter OTP sent to your Email',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 30),

                                    Form(
                                      key: formKey,
                                      child: Center(
                                        child: Pinput(
                                          length: 6,
                                          controller: _otpController,
                                          focusNode: focusNode,
                                          defaultPinTheme: defaultPinTheme,
                                          showCursor: true,
                                          keyboardType: TextInputType.text,
                                          inputFormatters: [],
                                          onCompleted: (pin) => _submitOTP(),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 24),

                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: ElevatedButton(
                                        onPressed: _submitOTPs,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primaryColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: const [
                                            Text(
                                              'Proceed',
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
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Blurred loading overlay
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.2),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: primaryColor),
                            SizedBox(height: 16),
                            Text(
                              'Verifying OTP...',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ),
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
