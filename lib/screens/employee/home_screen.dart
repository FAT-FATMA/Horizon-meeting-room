// screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/notifications/notification_cubit.dart';
import 'package:horizon_meeting_room/routing/app_router.dart';
import 'package:horizon_meeting_room/theme/text_style.dart';
import 'package:horizon_meeting_room/widgets/book_room_card.dart';
import 'package:horizon_meeting_room/widgets/main_bottom_nav.dart';
import 'package:horizon_meeting_room/widgets/metting_cards.dart';
import 'package:horizon_meeting_room/widgets/state-cards.dart';

import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/auth/auth_state.dart';
import '../../cubit/home/home_cubit.dart';
import '../../cubit/home/home_state.dart';
import '../../theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;

    // AuthGate only shows HomeScreen once authenticated, but guard anyway.
    if (authState is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }
    // Setup Firebase Cloud Messaging for this user.
    NotificationCubit().setup(authState.user.uid);
    return BlocProvider(
      create: (_) => HomeCubit()..loadHome(authState.user.uid),
      child: _HomeScreenBody(userName: authState.user.name),
    );
  }
}

class _HomeScreenBody extends StatelessWidget {
  final String userName;
  const _HomeScreenBody({required this.userName});

  String _greetingForNow() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _formatHour(int hour) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:00 $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Image.asset(
          'assets/horizon-logo-removebg.png',
          width: 130,
          fit: BoxFit.contain,
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: wire up once notifications feature exists
            },
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is HomeError) {
            return Center(
              child: Text(state.message, style: AppTextStyles.body),
            );
          }

          final loaded = state as HomeLoaded;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_greetingForNow(), style: AppTextStyles.subtitle),
                Text(userName, style: AppTextStyles.heading),
                const SizedBox(height: 20),
                const BookRoomCard(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        value: '${loaded.roomsFreeNow}',
                        label: 'Rooms free now',
                        valueColor: AppColors.available,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        value: '${loaded.meetingsTodayCount}',
                        label: 'Your meetings today',
                        valueColor: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Today's meetings", style: AppTextStyles.title),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.myMeetings),
                      child: const Text('See all'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (loaded.todaysMeetings.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'No meetings booked for today.',
                      style: AppTextStyles.small,
                    ),
                  )
                else
                  for (final meeting in loaded.todaysMeetings) ...[
                    MeetingTile(
                      title: meeting.title,
                      room: meeting.roomName,
                      time:
                          '${_formatHour(meeting.startHour)} – ${_formatHour(meeting.endHour)}',
                      status: meeting.displayStatus, 
                    ),
                    const SizedBox(height: 10),
                  ],
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const MainBottomNav(currentIndex: 0),
    );
  }
}
