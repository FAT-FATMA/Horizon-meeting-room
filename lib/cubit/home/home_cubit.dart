// cubits/home/home_cubit.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final _roomsRef = FirebaseFirestore.instance.collection('rooms');
  final _bookingsRef = FirebaseFirestore.instance.collection('bookings');

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _bookingsSub;
  int _totalRooms = 0;

  HomeCubit() : super(HomeInitial());

  Future<void> loadHome(String uid) async {
    emit(HomeLoading());
    try {
      // Total rooms rarely changes, so one read is enough.
      final roomsSnapshot = await _roomsRef.get();
      _totalRooms = roomsSnapshot.docs.length;

      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);

      // Live-listen to today's bookings so the dashboard updates itself
      // the moment something changes (a new booking, a cancellation, etc.)
      await _bookingsSub?.cancel();
      _bookingsSub = _bookingsRef
          .where('date', isEqualTo: Timestamp.fromDate(startOfDay))
          .where('status', isEqualTo: 'upcoming')
          .snapshots()
          .listen(
        (snapshot) => _handleTodaysBookings(snapshot, uid),
        onError: (_) => emit(HomeError("Couldn't load your dashboard. Try again.")),
      );
    } catch (e) {
      emit(HomeError("Couldn't load your dashboard: $e Try again."));
    }
    
  }

  void _handleTodaysBookings(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    String uid,
  ) {
    final allTodaysBookings = snapshot.docs
        .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
        .toList();

    final currentHour = DateTime.now().hour;
    final occupiedRoomIds = allTodaysBookings
        .where((b) => currentHour >= b.startHour && currentHour < b.endHour)
        .map((b) => b.roomId)
        .toSet();

    final myMeetings = allTodaysBookings.where((b) => b.organizerId == uid).toList()
      ..sort((a, b) => a.startHour.compareTo(b.startHour));

    final roomsFreeNow = (_totalRooms - occupiedRoomIds.length).clamp(0, _totalRooms);

    emit(HomeLoaded(
      todaysMeetings: myMeetings,
      roomsFreeNow: roomsFreeNow,
      meetingsTodayCount: myMeetings.length,
    ));
  }

  @override
  Future<void> close() {
    _bookingsSub?.cancel();
    return super.close();
  }
}