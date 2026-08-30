// cubits/booking/booking_state.dart
abstract class BookingState {}

class BookingInitial extends BookingState {}

class BookingSubmitting extends BookingState {}

class BookingSuccess extends BookingState {}

class BookingError extends BookingState {
  final String message;
  BookingError(this.message);
}