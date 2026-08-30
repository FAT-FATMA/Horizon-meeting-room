// screens/available_rooms_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/screens/employee/confirm_booking_screen.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';
import '../../cubit/rooms/rooms_cubit.dart';
import '../../cubit/rooms/rooms_state.dart';
import '../../models/room_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/room_card.dart';

class AvailableRoomsScreen extends StatelessWidget {
  final DateTime date;
  final int startHour;
  final int durationHours;
  final int attendees;

  const AvailableRoomsScreen({
    super.key,
    required this.date,
    required this.startHour,
    required this.durationHours,
    required this.attendees,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RoomsCubit ()
        ..loadAvailableRooms(
          attendees: attendees,
          date: date,
          startHour: startHour,
          durationHours: durationHours,
        ),
      
      child: Scaffold(
        appBar: AppBar(title: const Text('Available rooms')),
        body: BlocBuilder<RoomsCubit, RoomsState>(
          builder: (context, state) {
            if (state is RoomsLoading || state is RoomsInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is RoomsError) {
              return Center(child: Text(state.message, style: AppTextStyles.body));
            }

            final loaded = state as RoomsLoaded;

            if (loaded.rooms.isEmpty) {
              return Center(
                child: Text('No rooms fit that many attendees.', style: AppTextStyles.body),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Available rooms', style: AppTextStyles.title),
                    Text(
                      '${loaded.availableCount} match${loaded.availableCount == 1 ? '' : 'es'}',
                      style: AppTextStyles.small,
                    ),
                  ],
                ),
                if (loaded.recommended != null) ...[
                  const SizedBox(height: 12),
                  _RecommendedBanner(room: loaded.recommended!),
                ],
                const SizedBox(height: 16),
                for (final availability in loaded.rooms) ...[
                  RoomCard(
                    availability: availability,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConfirmBookingScreen(
                            room: availability.room,
                            date: date,
                            startHour: startHour,
                            durationHours: durationHours,
                            attendees: attendees,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RecommendedBanner extends StatelessWidget {
  final RoomModel room;
  const _RecommendedBanner({required this.room});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.availableBackground,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.available, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Recommended: ${room.name} (capacity ${room.capacity})',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.available),
            ),
          ),
        ],
      ),
    );
  }
}