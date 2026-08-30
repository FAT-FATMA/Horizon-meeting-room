import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/auth/auth_cubit.dart';
import 'package:horizon_meeting_room/firebase_options.dart';
import 'package:horizon_meeting_room/routing/app_router.dart';
import 'package:horizon_meeting_room/screens/auth/auth_gate.dart';
import 'package:horizon_meeting_room/theme/app_theme.dart';

// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint(' Firebase projectId: ${Firebase.app().options.projectId}');
  debugPrint(' Firebase appId: ${Firebase.app().options.appId}');
  debugPrint(' Firebase databaseURL: ${Firebase.app().options.databaseURL}');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        // initialRoute: AppRoutes.login,
        home: const AuthGate(),
        onGenerateRoute: AppRouter.onGenerateRoute,
        theme: AppTheme.lightTheme,
      ),
    );
  }
}
