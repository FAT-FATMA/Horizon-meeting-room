// screens/auth/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/auth/auth_cubit.dart';
import 'package:horizon_meeting_room/cubit/auth/auth_state.dart';
import 'package:horizon_meeting_room/screens/auth/login_screen.dart';
import 'package:horizon_meeting_room/screens/employee/home_screen.dart';
import 'package:horizon_meeting_room/screens/employee/splash_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      // Only rebuild for the states that should actually change which
      // top-level screen is showing. AuthLoading (fired during an
      // in-progress sign-in) and AuthError used to also trigger a rebuild
      // here, which briefly swapped LoginScreen out for SplashScreen mid-
      // login — LoginScreen already shows its own spinner via its own
      // BlocConsumer, so AuthGate doesn't need to react to that state at all.
      buildWhen: (previous, current) =>
          current is AuthInitial ||
          current is AuthAuthenticated ||
          current is AuthUnauthenticated,
      builder: (context, state) {
        if (state is AuthInitial) {
          return const SplashScreen();
        }
        if (state is AuthAuthenticated) return const HomeScreen();
        return const LoginScreen();
      },
    );
  }
}
