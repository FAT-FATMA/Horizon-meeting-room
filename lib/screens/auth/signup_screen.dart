// screens/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/auth/auth_cubit.dart';
import 'package:horizon_meeting_room/cubit/auth/auth_state.dart';
import 'package:horizon_meeting_room/routing/app_router.dart';
import 'package:horizon_meeting_room/widgets/custom_elevated_button.dart';
import 'package:horizon_meeting_room/widgets/custom_text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailController = TextEditingController();

  final _passwordController = TextEditingController();

  final _nameController = TextEditingController();

  final _positionController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _showValidation = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            Navigator.pushReplacementNamed(context, AppRoutes.home);
          }

          if (state is AuthError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/horizon-logo-removebg.png',
                        width: 200,
                      ),
                      const SizedBox(height: 24),
                      CustomTextField(
                        controller: _nameController,
                        hintText: 'Name',

                        onTap: () {
                          if (!_showValidation) {
                            setState(() {
                              _showValidation = true;
                            });

                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              _formKey.currentState?.validate();
                            });
                          }
                        },

                        autovalidateMode: _showValidation
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _positionController,
                        hintText: 'Position',
                        keyboardType: TextInputType.text,
                        autovalidateMode: _showValidation
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Position is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _emailController,
                        hintText: 'Email',
                        keyboardType: TextInputType.emailAddress,
                        autovalidateMode: _showValidation
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email is required';
                          }
                          if (!value.contains('@')) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: _passwordController,
                        hintText: 'Password',
                        obscureText: true,
                        autovalidateMode: _showValidation
                            ? AutovalidateMode.onUserInteraction
                            : AutovalidateMode.disabled,

                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 8) {
                            return 'Password must be at least 8 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      CustomElevatedButton(
                        text: 'Sign Up',
                        onPressed: isLoading
                            ? null
                            : () {
                                if (_formKey.currentState?.validate() ??
                                    false) {
                                  context.read<AuthCubit>().signUp(
                                    email: _emailController.text.trim(),
                                    password: _passwordController.text.trim(),
                                    name: _nameController.text.trim(),
                                    position: _positionController.text.trim(),
                                  );
                                } else {
                                  setState(() {
                                    _showValidation = true;
                                  });
                                }
                              },
                      ),

                      // isLoading: isLoading,
                      TextButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, AppRoutes.login),
                        child: const Text("already have an account? Log in"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
