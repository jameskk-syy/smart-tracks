import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:nusuf/domain/bloc/auth/bloc/auth_bloc.dart';
import 'package:nusuf/ui/pages/auth/otp.dart';
import 'package:nusuf/ui/pages/dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _acceptedPrivacy = false;
  final AuthBloc _authBloc = AuthBloc();
  bool _obscurePassword = true;

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_acceptedPrivacy) {
        IconSnackBar.show(
          context,
          snackBarType: SnackBarType.fail,
          label: "You must accept the privacy policy.",
        );
        return;
      }

      setState(() {
        isLoading = true;
      });

      //  Navigator.push(context, MaterialPageRoute(builder: (context)=> DashboardPage()));

      _authBloc.add(
        AuthLoginEvent(
          identifier: _usernameController.text.trim(),
          password: _passwordController.text.trim(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _authBloc.close();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFFB40001);

    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<AuthBloc, AuthState>(
        bloc: _authBloc,
        listenWhen: (previous, current) => current is AuthActionState,
        buildWhen: (previous, current) => current is! AuthActionState,
        listener: (context, state) {
          if (state is AuthSuccessState) {
            setState(() => isLoading = false);

            if (state.role == "Project Leader" ||
                state.role == "Community Initiator" 
              ) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => OTPPage()),
              );
            } else {
              IconSnackBar.show(
                context,
                snackBarType: SnackBarType.fail,
                label: "Access restricted, contact admin",
              );
              // ScaffoldMessenger.of(context).showSnackBar(

              //   SnackBar(
              //     content: Text("Access restricted, contact admin"),
              //     backgroundColor: Colors.red,
              //   ),
              // );
            }
          } else if (state is AuthErrorState) {
            setState(() => isLoading = false);
            // ScaffoldMessenger.of(context).showSnackBar(
            //   SnackBar(
            //     content: Text(state.message),
            //     backgroundColor: Colors.red,
            //   ),
            // );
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
                    return AbsorbPointer(
                      absorbing: isLoading,
                      child: Opacity(
                        opacity: isLoading ? 0.5 : 1.0,
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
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
                                          'Login to Proceed',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const SizedBox(height: 30),
                                        Form(
                                          key: _formKey,
                                          child: Column(
                                            children: [
                                              TextFormField(
                                                controller: _usernameController,
                                                decoration:
                                                    const InputDecoration(
                                                      hintText:
                                                          'Enter email address or  phone number',
                                                      filled: true,
                                                      fillColor: Colors.white,
                                                      border:
                                                          OutlineInputBorder(),
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                            vertical: 14,
                                                            horizontal: 12,
                                                          ),
                                                    ),
                                                validator: (value) =>
                                                    value == null ||
                                                        value.isEmpty
                                                    ? 'Please enter your username'
                                                    : null,
                                              ),
                                              const SizedBox(height: 16),
                                              TextFormField(
                                                controller: _passwordController,
                                                obscureText: _obscurePassword,
                                                decoration: InputDecoration(
                                                  hintText: 'Enter Password',
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  border: OutlineInputBorder(),
                                                  contentPadding:
                                                      EdgeInsets.symmetric(
                                                        vertical: 14,
                                                        horizontal: 12,
                                                      ),
                                                  suffixIcon: IconButton(
                                                    icon: Icon(
                                                      _obscurePassword
                                                          ? Icons.visibility_off
                                                          : Icons.visibility,
                                                    ),
                                                    onPressed: () {
                                                      setState(() {
                                                        _obscurePassword =
                                                            !_obscurePassword;
                                                      });
                                                    },
                                                  ),
                                                ),
                                                validator: (value) =>
                                                    value == null ||
                                                        value.isEmpty
                                                    ? 'Please enter your password'
                                                    : null,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 24),
                                        SizedBox(
                                          width: double.infinity,
                                          height: 48,
                                          child: ElevatedButton(
                                            onPressed: _submitForm,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: primaryColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: const [
                                                Text(
                                                  'Get Started',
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
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Checkbox(
                                              value: _acceptedPrivacy,
                                              onChanged: (value) {
                                                setState(
                                                  () => _acceptedPrivacy =
                                                      value ?? false,
                                                );
                                              },
                                              activeColor: primaryColor,
                                            ),
                                            const Expanded(
                                              child: Text.rich(
                                                TextSpan(
                                                  text:
                                                      'By proceeding you accept the ',
                                                  children: [
                                                    TextSpan(
                                                      text: 'privacy policy',
                                                      style: TextStyle(
                                                        color: primaryColor,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                style: TextStyle(fontSize: 12),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (isLoading) const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }
}
