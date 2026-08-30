// screens/my_meetings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/meetings/meetings_cubit.dart';
import 'package:horizon_meeting_room/cubit/meetings/meetings_state.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../models/booking_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/main_bottom_nav.dart';

class MyMeetingsScreen extends StatelessWidget {
  const MyMeetingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    if (authState is! AuthAuthenticated) return const SizedBox.shrink();

    return BlocProvider(
      create: (_) => MeetingsCubit()..loadMyMeetings(authState.user.uid),
      child: Scaffold(
        appBar: AppBar(title: const Text('My meetings')),
        body: BlocBuilder<MeetingsCubit, MeetingsState>(
          builder: (context, state) {
            if (state is MeetingsLoading || state is MeetingsInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is MeetingsError) {
              return Center(
                child: Text(state.message, style: AppTextStyles.body),
              );
            }

            final meetings = (state as MeetingsLoaded).meetings;
            if (meetings.isEmpty) {
              return Center(
                child: Text(
                  'No meetings booked yet.',
                  style: AppTextStyles.body,
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: meetings.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _MeetingCard(meeting: meetings[i]),
            );
          },
        ),
        bottomNavigationBar: const MainBottomNav(currentIndex: 1),
      ),
    );
  }
}

class _MeetingCard extends StatelessWidget {
  final BookingModel meeting;
  const _MeetingCard({required this.meeting});

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    final isUpcoming = meeting.displayStatus == 'upcoming';
    final badgeBg = meeting.displayStatus == 'cancelled'
        ? AppColors.bookedBackground
        : meeting.displayStatus == 'completed'
        ? AppColors.disabled
        : AppColors.availableBackground;
    final badgeFg = meeting.displayStatus == 'cancelled'
        ? AppColors.booked
        : meeting.displayStatus == 'completed'
        ? AppColors.textSecondary
        : AppColors.available;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(meeting.title, style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${meeting.roomName} · ${meeting.date.day}/${meeting.date.month} · '
                      '${_formatHour(meeting.startHour)} – ${_formatHour(meeting.endHour)}',
                      style: AppTextStyles.small,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  meeting.displayStatus[0].toUpperCase() +
                      meeting.displayStatus.substring(1),
                  style: AppTextStyles.small.copyWith(
                    color: badgeFg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (isUpcoming) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    context.read<MeetingsCubit>().cancelMeeting(meeting.id),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  foregroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
