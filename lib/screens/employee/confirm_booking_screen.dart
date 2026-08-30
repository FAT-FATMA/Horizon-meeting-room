// screens/confirm_booking_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../cubit/booking/booking_cubit.dart';
import '../../cubit/booking/booking_state.dart';
import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_elevated_button.dart';
import '../../widgets/custom_text_field.dart';

class ConfirmBookingScreen extends StatefulWidget {
  final RoomModel room;
  final DateTime date;
  final int startHour;
  final int durationHours;
  final int attendees;

  const ConfirmBookingScreen({
    super.key,
    required this.room,
    required this.date,
    required this.startHour,
    required this.durationHours,
    required this.attendees,
  });

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String get _timeRange {
    final end = widget.startHour + widget.durationHours;
    return '${widget.startHour}:00 – $end:00';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BookingCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Confirm booking')),
        body: BlocConsumer<BookingCubit, BookingState>(
          listener: (context, state) {
            if (state is BookingSuccess) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
            if (state is BookingError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final isSubmitting = state is BookingSubmitting;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SummaryCard(
                      room: widget.room,
                      date: widget.date,
                      timeRange: _timeRange,
                      attendees: widget.attendees,
                    ),
                    const SizedBox(height: 20),
                    Text('Meeting title', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _titleController,
                      hintText: 'Weekly design review',
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Enter a meeting title';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Text('Notes (optional)', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: 8),
                    CustomTextField(
                      controller: _notesController,
                      hintText: 'Anything the room should be set up for',
                    ),
                    const SizedBox(height: 24),
                    CustomElevatedButton(
                      text: 'Confirm booking',
                      isLoading: isSubmitting,
                      onPressed: isSubmitting
                          ? null
                          : () {
                              if (!(_formKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              final authState = context.read<AuthCubit>().state;
                              if (authState is! AuthAuthenticated) return;

                              context.read<BookingCubit>().confirmBooking(
                                BookingModel(
                                  id: '',
                                  title: _titleController.text.trim(),
                                  roomId: widget.room.id,
                                  roomName: widget.room.name,
                                  organizerId: authState.user.uid,
                                  date: widget.date,
                                  startHour: widget.startHour,
                                  durationHours: widget.durationHours,
                                  attendees: widget.attendees,
                                  notes: _notesController.text.trim(),
                                  status: 'upcoming',
                                  organizerName: authState.user.name,
                                ),
                              );
                            },
                    ),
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

class _SummaryCard extends StatelessWidget {
  final RoomModel room;
  final DateTime date;
  final String timeRange;
  final int attendees;

  const _SummaryCard({
    required this.room,
    required this.date,
    required this.timeRange,
    required this.attendees,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SummaryRow(label: 'Room', value: room.name),
          _SummaryRow(
            label: 'When',
            value: '${date.day}/${date.month} · $timeRange',
          ),
          _SummaryRow(label: 'Attendees', value: '$attendees people'),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.small),
          Text(value, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }
}
