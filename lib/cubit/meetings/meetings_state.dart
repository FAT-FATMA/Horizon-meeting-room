// cubits/meetings/meetings_state.dart
import '../../models/booking_model.dart';

abstract class MeetingsState {}

class MeetingsInitial extends MeetingsState {}
class MeetingsLoading extends MeetingsState {}
class MeetingsLoaded extends MeetingsState {
  final List<BookingModel> meetings; // sorted by date, then start hour
  MeetingsLoaded(this.meetings);
}
class MeetingsError extends MeetingsState {
  final String message;
  MeetingsError(this.message);
}