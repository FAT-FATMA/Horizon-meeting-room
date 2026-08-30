// cubits/admin/all_bookings_cubit.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking_model.dart';
import 'all_bookings_state.dart';

class AllBookingsCubit extends Cubit<AllBookingsState> {
  final _bookings = FirebaseFirestore.instance.collection('bookings');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  AllBookingsCubit() : super(AllBookingsInitial());

  void loadAllBookings() {
    emit(AllBookingsLoading());
    _sub?.cancel();
    // No .where()/.orderBy() at all here — this is every booking, every
    // organizer, so there's nothing to filter by. Sorted client-side,
    // most recent date first, so today/upcoming naturally floats to the top.
    _sub = _bookings.snapshots().listen((snapshot) {
      final bookings = snapshot.docs
          .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
          .toList()
        ..sort((a, b) {
          final dateCompare = b.date.compareTo(a.date);
          if (dateCompare != 0) return dateCompare;
          return a.startHour.compareTo(b.startHour);
        });
      emit(AllBookingsLoaded(bookings));
    }, onError: (_) => emit(AllBookingsError("Couldn't load bookings. Try again.")));
  }

  Future<void> cancelBooking(String bookingId) async {
    await _bookings.doc(bookingId).update({'status': 'cancelled'});
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}