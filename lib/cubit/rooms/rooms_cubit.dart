// cubits/rooms/rooms_cubit.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import 'rooms_state.dart';

class RoomsCubit extends Cubit<RoomsState> {
  final _rooms = FirebaseFirestore.instance.collection('rooms');
  final _bookings = FirebaseFirestore.instance.collection('bookings');

  RoomsCubit() : super(RoomsInitial());

  Future<void> loadAvailableRooms({
    required int attendees,
    required DateTime date,
    required int startHour,
    required int durationHours,
  }) async {
    emit(RoomsLoading());
    try {
      // Rooms big enough for the meeting, smallest capacity first — this
      // ordering is what makes the "Recommended" room always the
      // best-fit (closest capacity) room among the ones actually free.
      final roomsSnapshot = await _rooms
          .where('capacity', isGreaterThanOrEqualTo: attendees)
          .orderBy('capacity')
          .get();
      final candidateRooms = roomsSnapshot.docs
          .map((doc) => RoomModel.fromMap(doc.id, doc.data()))
          .toList();

      // Existing bookings on that date, so we can check overlap per room
      final startOfDay = DateTime(date.year, date.month, date.day);
      final bookingsSnapshot = await _bookings
          .where('date', isEqualTo: Timestamp.fromDate(startOfDay))
          .where('status', isEqualTo: 'upcoming')
          .get();
      final existingBookings = bookingsSnapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList();

      final requestedEnd = startHour + durationHours;

      final results = candidateRooms.map((room) {
        final overlaps = existingBookings.any((b) {
          if (b.roomId != room.id) return false;
          return startHour < b.endHour && requestedEnd > b.startHour;
        });
        return RoomAvailability(room: room, isAvailable: !overlaps);
      }).toList();

      // Recommended = smallest AVAILABLE room that still fits. Booked
      // rooms are skipped even if they'd otherwise be the closest match —
      // e.g. Room A (6) is booked but Room B (10) is free for an 8-person
      // meeting: Room B gets recommended, not the closer-fitting Room A.
      final firstAvailable = results.firstWhere(
        (r) => r.isAvailable,
        orElse: () => RoomAvailability(
          room: RoomModel(
            id: '',
            name: '',
            capacity: 0,
            floor: 0,
            equipment: [],
          ),
          isAvailable: false,
        ),
      );

      emit(
        RoomsLoaded(
          rooms: results,
          recommended: firstAvailable.isAvailable ? firstAvailable.room : null,
        ),
      );
    } catch (e) {
      emit(RoomsError("Couldn't load rooms. Try again."));
    }
  }
}
