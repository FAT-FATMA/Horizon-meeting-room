import 'package:flutter/material.dart';
import 'package:horizon_meeting_room/theme/app_colors.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

class MeetingTile extends StatelessWidget {
  final String title;
  final String room;
  final String time;
  final String status;

  const MeetingTile({
    super.key,
    required this.title,
    required this.room,
    required this.time,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final bg = status == 'cancelled'
        ? AppColors.bookedBackground
        : status == 'completed'
        ? AppColors.disabled
        : AppColors.availableBackground;
    final fg = status == 'cancelled'
        ? AppColors.booked
        : status == 'completed'
        ? AppColors.textSecondary
        : AppColors.available;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyMedium),
                const SizedBox(height: 2),
                Text('$room · $time', style: AppTextStyles.small),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status[0].toUpperCase() + status.substring(1),
              style: AppTextStyles.small.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
