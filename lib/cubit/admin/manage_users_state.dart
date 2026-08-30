// cubits/admin/manage_users_state.dart
import '../../models/app_user_model.dart';

abstract class ManageUsersState {}

class ManageUsersInitial extends ManageUsersState {}

class ManageUsersLoading extends ManageUsersState {}

class ManageUsersLoaded extends ManageUsersState {
  final List<AppUserModel> users; // sorted: admins first, then by name
  ManageUsersLoaded(this.users);
}

class ManageUsersError extends ManageUsersState {
  final String message;
  ManageUsersError(this.message);
}