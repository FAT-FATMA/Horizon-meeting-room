// screens/admin/all_bookings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/booking/all_bookings_cubit.dart';
import 'package:horizon_meeting_room/cubit/booking/all_bookings_state.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../../models/booking_model.dart';
import '../../theme/app_colors.dart';

class AllBookingsScreen extends StatelessWidget {
  const AllBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AllBookingsCubit()..loadAllBookings(),
      child: Scaffold(
        appBar: AppBar(title: const Text('All bookings')),
        body: BlocBuilder<AllBookingsCubit, AllBookingsState>(
          builder: (context, state) {
            if (state is AllBookingsLoading || state is AllBookingsInitial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is AllBookingsError) {
              return Center(
                child: Text(state.message, style: AppTextStyles.body),
              );
            }

            final bookings = (state as AllBookingsLoaded).bookings;
            if (bookings.isEmpty) {
              return Center(
                child: Text('No bookings yet.', style: AppTextStyles.body),
              );
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: bookings.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) =>
                      _BookingCard(booking: bookings[i]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  const _BookingCard({required this.booking});

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    final isUpcoming = booking.displayStatus == 'upcoming';
    final badgeBg = booking.displayStatus == 'cancelled'
        ? AppColors.bookedBackground
        : booking.displayStatus == 'completed'
        ? AppColors.disabled
        : AppColors.availableBackground;
    final badgeFg = booking.displayStatus == 'cancelled'
        ? AppColors.booked
        : booking.displayStatus == 'completed'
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
                    Text(booking.title, style: AppTextStyles.bodyMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${booking.roomName} · ${booking.date.day}/${booking.date.month} · '
                      '${_formatHour(booking.startHour)} – ${_formatHour(booking.endHour)}',
                      style: AppTextStyles.small,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'By ${booking.organizerName.isNotEmpty ? booking.organizerName : "Unknown"} · '
                      '${booking.attendees} attendees',
                      style: AppTextStyles.small.copyWith(
                        color: AppColors.textLight,
                      ),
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
                  booking.displayStatus[0].toUpperCase() +
                      booking.displayStatus.substring(1),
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
                    context.read<AllBookingsCubit>().cancelBooking(booking.id),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  foregroundColor: AppColors.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Cancel booking'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
