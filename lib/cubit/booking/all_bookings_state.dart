// cubits/admin/all_bookings_state.dart
import '../../models/booking_model.dart';

abstract class AllBookingsState {}

class AllBookingsInitial extends AllBookingsState {}

class AllBookingsLoading extends AllBookingsState {}

class AllBookingsLoaded extends AllBookingsState {
  final List<BookingModel> bookings; // newest date first
  AllBookingsLoaded(this.bookings);
}

class AllBookingsError extends AllBookingsState {
  final String message;
  AllBookingsError(this.message);
}