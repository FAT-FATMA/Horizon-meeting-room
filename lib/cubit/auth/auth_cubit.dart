// cubits/auth/auth_cubit.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/app_user_model.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference<Map<String, dynamic>> _users = FirebaseFirestore
      .instance
      .collection('users');

  late final StreamSubscription<User?> _authSub;

  AuthCubit() : super(AuthInitial()) {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  Future<void> _onAuthChanged(User? firebaseUser) async {
    // A fixed minimum splash time, applied the SAME way whether the user is
    // logged in or not. This removes the guesswork of "maybe still
    // restoring the session" — the splash always shows for exactly this
    // long, so there's no race with how fast the device boots the app.
    final minSplash = Future.delayed(const Duration(milliseconds: 800));

    if (firebaseUser == null) {
      await minSplash;
      emit(AuthUnauthenticated());
      return;
    }

    final docFuture = _users.doc(firebaseUser.uid).get();
    final results = await Future.wait([docFuture, minSplash]);
    final doc = results[0] as DocumentSnapshot<Map<String, dynamic>>;

    if (!doc.exists || doc.data() == null) {
      emit(AuthUnauthenticated());
      return;
    }
    emit(
      AuthAuthenticated(AppUserModel.fromMap(firebaseUser.uid, doc.data()!)),
    );
  }

  @override
  Future<void> close() {
    _authSub.cancel();
    return super.close();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required String position,
  }) async {
    emit(AuthLoading());
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = AppUserModel(
        uid: credential.user!.uid,
        name: name,
        email: email,
        role: 'employee',
        position: position,
      );
      await _users.doc(user.uid).set(user.toMap());
      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_friendlyMessage(e.code)));
    } on FirebaseException catch (e) {
      emit(
        AuthError(
          'Could not save your profile (${e.code}). Check Firestore rules.',
        ),
      );
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        emit(AuthError('Unable to sign in. Please try again.'));
        return;
      }
      final doc = await _users.doc(firebaseUser.uid).get();
      if (!doc.exists || doc.data() == null) {
        await _auth.signOut();
        emit(
          AuthError(
            'Your account information could not be found. Please contact support.',
          ),
        );
        return;
      }
      emit(
        AuthAuthenticated(AppUserModel.fromMap(firebaseUser.uid, doc.data()!)),
      );
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_friendlyMessage(e.code)));
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    emit(AuthUnauthenticated());
  }

  String _friendlyMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists for that email.';
      case 'invalid-email':
        return 'That email address looks invalid.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
