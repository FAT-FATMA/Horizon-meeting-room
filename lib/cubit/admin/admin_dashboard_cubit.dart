// cubits/admin/admin_dashboard_cubit.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horizon_meeting_room/cubit/admin/admin_dashboard_state.dart';

import '../../models/booking_model.dart';
import '../../models/room_model.dart';

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final _roomsRef = FirebaseFirestore.instance.collection('rooms');
  final _bookingsRef = FirebaseFirestore.instance.collection('bookings');

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _roomsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _bookingsSub;

  List<RoomModel> _rooms = [];
  List<BookingModel> _todaysBookings = [];

  AdminDashboardCubit() : super(AdminDashboardInitial());

  void loadDashboard() {
    emit(AdminDashboardLoading());

    _roomsSub?.cancel();
    _roomsSub = _roomsRef.snapshots().listen((snapshot) {
      _rooms = snapshot.docs.map((d) => RoomModel.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => a.capacity.compareTo(b.capacity));
      _emitLoaded();
    }, onError: (_) => emit(AdminDashboardError("Couldn't load rooms. Try again.")));

    final startOfDay = DateTime.now();
    final normalizedStart = DateTime(startOfDay.year, startOfDay.month, startOfDay.day);

    _bookingsSub?.cancel();
    _bookingsSub = _bookingsRef
        .where('date', isEqualTo: Timestamp.fromDate(normalizedStart))
        .snapshots()
        .listen((snapshot) {
      _todaysBookings =
          snapshot.docs.map((d) => BookingModel.fromMap(d.id, d.data())).toList();
      _emitLoaded();
    }, onError: (_) => emit(AdminDashboardError("Couldn't load bookings. Try again.")));
  }

  void _emitLoaded() {
    final currentHour = DateTime.now().hour;
    final upcoming = _todaysBookings.where((b) => b.status == 'upcoming').toList();
    final occupiedRoomIds = upcoming
        .where((b) => currentHour >= b.startHour && currentHour < b.endHour)
        .map((b) => b.roomId)
        .toSet();
    final cancelledCount = _todaysBookings.where((b) => b.status == 'cancelled').length;

    emit(AdminDashboardLoaded(
      rooms: _rooms,
      totalRooms: _rooms.length,
      roomsOccupiedNow: occupiedRoomIds.length,
      meetingsTodayCount: upcoming.length,
      cancelledTodayCount: cancelledCount,
    ));
  }

  Future<void> addRoom(RoomModel room) async {
    await _roomsRef.doc().set(room.toMap());
  }

  Future<void> updateRoom(RoomModel room) async {
    await _roomsRef.doc(room.id).update(room.toMap());
  }

  Future<void> deleteRoom(String roomId) async {
    await _roomsRef.doc(roomId).delete();
  }

  @override
  Future<void> close() {
    _roomsSub?.cancel();
    _bookingsSub?.cancel();
    return super.close();
  }
}