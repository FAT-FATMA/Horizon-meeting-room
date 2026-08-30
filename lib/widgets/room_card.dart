// widgets/room_card.dart
import 'package:flutter/material.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../models/room_model.dart';
import '../theme/app_colors.dart';

class RoomCard extends StatelessWidget {
  final RoomAvailability availability;
  final VoidCallback? onTap;

  const RoomCard({super.key, required this.availability, this.onTap});

  @override
  Widget build(BuildContext context) {
    final room = availability.room;
    final isAvailable = availability.isAvailable;

    return Opacity(
      opacity: isAvailable ? 1 : 0.55,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: isAvailable ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        room.name,
                        style: AppTextStyles.title.copyWith(
                          color: isAvailable
                              ? AppColors.textPrimary
                              : AppColors.textLight,
                        ),
                      ),
                    ),
                    _StatusBadge(isAvailable: isAvailable),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Capacity ${room.capacity} · Floor ${room.floor} · ${room.equipment.join(" + ")}',
                  style: AppTextStyles.small.copyWith(
                    color: isAvailable
                        ? AppColors.textSecondary
                        : AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isAvailable;
  const _StatusBadge({required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    final bg = isAvailable
        ? AppColors.availableBackground
        : AppColors.bookedBackground;
    final fg = isAvailable ? AppColors.available : AppColors.booked;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        isAvailable ? 'Available' : 'Booked',
        style: AppTextStyles.small.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}