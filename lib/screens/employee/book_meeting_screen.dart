// screens/book_meeting_screen.dart
import 'package:flutter/material.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import 'available_rooms_screen.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_elevated_button.dart';

class BookMeetingScreen extends StatefulWidget {
  const BookMeetingScreen({super.key});

  @override
  State<BookMeetingScreen> createState() => _BookMeetingScreenState();
}

class _BookMeetingScreenState extends State<BookMeetingScreen> {
  late DateTime _selectedDate;
  int _duration = 1;
  int _attendees = 2;
  int? _startHour; // 9 .. 17

  static const _officeHours = [9, 10, 11, 12, 13, 14, 15, 16, 17];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  List<DateTime> get _next7Days =>
      List.generate(7, (i) => DateTime.now().add(Duration(days: i)));

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    if (isToday) return 'Today';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[date.weekday - 1];
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : hour;
    return '$displayHour:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book a meeting')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Date', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _next7Days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final date = _next7Days[i];
                  final isSelected =
                      date.day == _selectedDate.day &&
                      date.month == _selectedDate.month &&
                      date.year == _selectedDate.year;
                  return ChoiceChip(
                    label: Text(_dayLabel(date)),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _selectedDate = date),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            Text('Duration', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 10),
            Row(
              children: [1, 2, 3, 4].map((d) {
                final isSelected = _duration == d;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: d == 4 ? 0 : 8),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _duration = d;
                        _startHour =
                            null; // duration changed — old slot may not fit anymore
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          '${d}h',
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            Text('Attendees', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.people_outline_rounded,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$_attendees people',
                        style: AppTextStyles.bodyMedium,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _attendees > 1
                            ? () => setState(() => _attendees--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _attendees++),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text('Start time', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _officeHours.map((hour) {
                final isSelected = _startHour == hour;
                return GestureDetector(
                  onTap: () => setState(() => _startHour = hour),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    child: Text(
                      _formatHour(hour),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            CustomElevatedButton(
              text: 'Find available rooms',
              onPressed: _startHour == null
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AvailableRoomsScreen(
                            date: _selectedDate,
                            startHour: _startHour!,
                            durationHours: _duration,
                            attendees: _attendees,
                          ),
                        ),
                      );
                    },
            ),
            if (_startHour == null) ...[
              const SizedBox(height: 8),
              Text(
                'Pick a start time first',
                style: AppTextStyles.small.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}