// widgets/main_bottom_nav.dart
import 'package:flutter/material.dart';
import 'package:horizon_meeting_room/routing/app_router.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';

import '../theme/app_colors.dart';

// currentIndex: 0 = Home, 1 = Meetings, 2 = Profile (Book is a floating
// action in the middle, not a tab — tapping it pushes on top instead of
// replacing the current tab).
class MainBottomNav extends StatelessWidget {
  final int currentIndex;
  const MainBottomNav({super.key, required this.currentIndex});

  // void _goTo(BuildContext context, int index, Widget screen) {
  //   if (index == currentIndex) return;
  //   Navigator.of(
  //     context,
  //   ).pushReplacement(MaterialPageRoute(builder: (_) => screen));
  // }
  void _goTo(BuildContext context, int index, String route) {
    if (index == currentIndex) return;

    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: AppColors.surface,
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: 64,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home_rounded,
              label: 'Home',
              selected: currentIndex == 0,
              onTap: () => _goTo(context, 0, AppRoutes.home),
            ),
            _NavItem(
              icon: Icons.calendar_month_rounded,
              label: 'Meetings',
              selected: currentIndex == 1,
              onTap: () => _goTo(context, 1, AppRoutes.myMeetings),
            ),
            _NavItem(
              icon: Icons.add_circle,
              label: 'Book',
              selected: false,
              onTap: () {
                Navigator.of(context).pushNamed(AppRoutes.bookMeeting);
              },
            ),
            _NavItem(
              icon: Icons.person_outline_rounded,
              label: 'Profile',
              selected: currentIndex == 2,
              onTap: () => _goTo(context, 2, AppRoutes.profile),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textLight;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.small.copyWith(color: color)),
        ],
      ),
    );
  }
}
