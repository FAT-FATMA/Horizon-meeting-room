// cubits/admin/manage_users_cubit.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/app_user_model.dart';
import 'manage_users_state.dart';

class ManageUsersCubit extends Cubit<ManageUsersState> {
  final _users = FirebaseFirestore.instance.collection('users');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  ManageUsersCubit() : super(ManageUsersInitial());

  void loadUsers() {
    emit(ManageUsersLoading());
    _sub?.cancel();
    _sub = _users.snapshots().listen((snapshot) {
      final users = snapshot.docs
          .map((doc) => AppUserModel.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((a, b) {
          if (a.role != b.role) return a.role == 'admin' ? -1 : 1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      emit(ManageUsersLoaded(users));
    }, onError: (_) => emit(ManageUsersError("Couldn't load users. Try again.")));
  }

  Future<void> toggleRole(AppUserModel user) async {
    final newRole = user.role == 'admin' ? 'employee' : 'admin';
    await _users.doc(user.uid).update({'role': newRole});
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}