// screens/admin/manage_users_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../../cubit/admin/manage_users_cubit.dart';
import '../../cubit/admin/manage_users_state.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../models/app_user_model.dart';
import '../../theme/app_colors.dart';

class ManageUsersScreen extends StatelessWidget {
  const ManageUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // So we can label "(you)" and block self-demotion by mistake.
    final authState = context.watch<AuthCubit>().state;
    final currentUid = authState is AuthAuthenticated ? authState.user.uid : null;

    return BlocProvider(
      create: (_) => ManageUsersCubit()..loadUsers(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Manage users')),
        body: BlocBuilder<ManageUsersCubit, ManageUsersState>(
          builder: (context, state) {
            if (state is ManageUsersLoading || state is ManageUsersInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ManageUsersError) {
              return Center(child: Text(state.message, style: AppTextStyles.body));
            }

            final users = (state as ManageUsersLoaded).users;

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _UserTile(
                user: users[i],
                isSelf: users[i].uid == currentUid,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final AppUserModel user;
  final bool isSelf;
  const _UserTile({required this.user, required this.isSelf});

  @override
  Widget build(BuildContext context) {
    final isAdmin = user.role == 'admin';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(user.name.isEmpty ? user.email : user.name, style: AppTextStyles.bodyMedium),
                    if (isSelf) ...[
                      const SizedBox(width: 6),
                      Text('(you)', style: AppTextStyles.small),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  user.position.isNotEmpty ? '${user.position} · ${user.email}' : user.email,
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: isAdmin ? AppColors.primaryLight : AppColors.disabled,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isAdmin ? 'Admin' : 'Employee',
              style: AppTextStyles.small.copyWith(
                color: isAdmin ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: isAdmin ? 'Remove admin' : 'Make admin',
            icon: Icon(
              isAdmin ? Icons.remove_moderator_outlined : Icons.admin_panel_settings_outlined,
              color: isSelf ? AppColors.textLight : AppColors.primary,
            ),
            onPressed: isSelf
                ? null // don't let an admin accidentally demote themselves
                : () => context.read<ManageUsersCubit>().toggleRole(user),
          ),
        ],
      ),
    );
  }
}