// cubits/home/home_state.dart
import '../../models/booking_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<BookingModel> todaysMeetings; // this user's meetings today, sorted by time
  final int roomsFreeNow;                  // rooms not occupied at the current hour
  final int meetingsTodayCount;

  HomeLoaded({
    required this.todaysMeetings,
    required this.roomsFreeNow,
    required this.meetingsTodayCount,
  });
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}