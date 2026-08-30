// screens/admin/admin_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../../cubit/admin/admin_dashboard_cubit.dart';
import '../../cubit/admin/admin_dashboard_state.dart';
import '../../models/room_model.dart';
import '../../theme/app_colors.dart';
import 'add_edit_room_screen.dart';
import 'all_bookings_screen.dart';
import 'manage_users_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminDashboardCubit()..loadDashboard(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin dashboard'),
          actions: [
            IconButton(
              tooltip: 'All bookings',
              icon: const Icon(Icons.event_note_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AllBookingsScreen()),
              ),
            ),
            IconButton(
              tooltip: 'Manage users',
              icon: const Icon(Icons.people_outline_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ManageUsersScreen()),
              ),
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            backgroundColor: AppColors.primary,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<AdminDashboardCubit>(),
                  child: const AddEditRoomScreen(),
                ),
              ),
            ),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
        body: BlocBuilder<AdminDashboardCubit, AdminDashboardState>(
          builder: (context, state) {
            if (state is AdminDashboardLoading ||
                state is AdminDashboardInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AdminDashboardError) {
              return Center(
                child: Text(state.message, style: AppTextStyles.body),
              );
            }

            final loaded = state as AdminDashboardLoaded;

            // Centered, width-capped column — on a wide browser tab this
            // keeps cards a sane size instead of stretching edge to edge.
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text('Overview', style: AppTextStyles.title),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            // Each card caps out at ~170px wide — more columns
                            // appear automatically on wider screens instead of
                            // 2 huge cards stretching across the whole tab.
                            maxCrossAxisExtent: 170,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.3,
                          ),
                      itemCount: 5,
                      itemBuilder: (context, i) {
                        final tiles = [
                          _StatTile(
                            value: '${loaded.totalRooms}',
                            label: 'Total rooms',
                            color: AppColors.textPrimary,
                          ),
                          _StatTile(
                            value: "${loaded.meetingsTodayCount}",
                            label: "Today's meetings",
                            color: AppColors.primary,
                          ),
                          _StatTile(
                            value: '${loaded.roomsAvailableNow}',
                            label: 'Available now',
                            color: AppColors.available,
                          ),
                          _StatTile(
                            value: '${loaded.roomsOccupiedNow}',
                            label: 'Currently occupied',
                            color: AppColors.booked,
                          ),
                          _StatTile(
                            value: '${loaded.cancelledTodayCount}',
                            label: 'Cancelled today',
                            color: AppColors.textSecondary,
                          ),
                        ];
                        return tiles[i];
                      },
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Rooms', style: AppTextStyles.title),
                        Text(
                          '${loaded.rooms.length} total',
                          style: AppTextStyles.small,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (loaded.rooms.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'No rooms yet. Tap + to add one.',
                          style: AppTextStyles.small,
                        ),
                      )
                    else
                      for (final room in loaded.rooms) ...[
                        _RoomManagementTile(room: room),
                        const SizedBox(height: 10),
                      ],
                    const SizedBox(height: 80), // room for the FAB
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: AppTextStyles.heading.copyWith(color: color)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.small),
        ],
      ),
    );
  }
}

class _RoomManagementTile extends StatelessWidget {
  final RoomModel room;
  const _RoomManagementTile({required this.room});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(room.name, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 2),
                Text(
                  'Capacity ${room.capacity} · Floor ${room.floor}',
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.primary,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<AdminDashboardCubit>(),
                  child: AddEditRoomScreen(room: room),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: AppColors.error,
            ),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    final cubit = context.read<AdminDashboardCubit>();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete room?'),
        content: Text(
          'This removes "${room.name}" permanently. Existing bookings for it are not affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              cubit.deleteRoom(room.id);
              Navigator.pop(dialogContext);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
