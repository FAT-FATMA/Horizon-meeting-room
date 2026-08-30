// cubits/booking/booking_cubit.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking_model.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final _bookings = FirebaseFirestore.instance.collection('bookings');

  BookingCubit() : super(BookingInitial());

  Future<void> confirmBooking(BookingModel booking) async {
    emit(BookingSubmitting());
    try {
      // Strip the time-of-day so every booking on the same calendar day is
      // stored with an IDENTICAL "date" value (midnight). Without this,
      // two bookings made at different times of day never match on
      // isEqualTo queries — which silently broke "today's meetings" AND
      // the double-booking check below.
      final normalizedDate = DateTime(
        booking.date.year,
        booking.date.month,
        booking.date.day,
      );
      final normalizedBooking = BookingModel(
        id: booking.id,
        title: booking.title,
        roomId: booking.roomId,
        roomName: booking.roomName,
        organizerId: booking.organizerId,
        date: normalizedDate,
        startHour: booking.startHour,
        durationHours: booking.durationHours,
        attendees: booking.attendees,
        notes: booking.notes,
        status: booking.status,
        organizerName: booking.organizerName,

      );

      // Re-check the room is still free right before writing — someone else
      // could have booked it in the seconds since Available Rooms loaded.
      final snapshot = await _bookings
          .where('roomId', isEqualTo: normalizedBooking.roomId)
          .where('date', isEqualTo: Timestamp.fromDate(normalizedDate))
          .where('status', isEqualTo: 'upcoming')
          .get();

      final stillAvailable = snapshot.docs.every((doc) {
        final existing = BookingModel.fromMap(doc.id, doc.data());
        return !(normalizedBooking.startHour < existing.endHour &&
            normalizedBooking.endHour > existing.startHour);
      });

      if (!stillAvailable) {
        emit(BookingError(
            'This room was just booked for that time. Pick another slot.'));
        return;
      }

      await _bookings.doc().set(normalizedBooking.toMap());
      emit(BookingSuccess());
    } catch (e) {
      emit(BookingError('Something went wrong. Please try again.'));
    }
  }
}