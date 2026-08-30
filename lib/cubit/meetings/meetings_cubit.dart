// cubits/meetings/meetings_cubit.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/booking_model.dart';
import 'meetings_state.dart';

class MeetingsCubit extends Cubit<MeetingsState> {
  final _bookings = FirebaseFirestore.instance.collection('bookings');
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  MeetingsCubit() : super(MeetingsInitial());

  void loadMyMeetings(String uid) {
    emit(MeetingsLoading());
    _sub?.cancel();
    _sub = _bookings.where('organizerId', isEqualTo: uid).snapshots().listen(
      (snapshot) {
        final meetings =
            snapshot.docs
                .map((doc) => BookingModel.fromMap(doc.id, doc.data()))
                .toList()
              ..sort((a, b) {
                final dateCompare = a.date.compareTo(b.date);
                if (dateCompare != 0) return dateCompare;
                return a.startHour.compareTo(b.startHour);
              });
        emit(MeetingsLoaded(meetings));
      },
      onError: (_) =>
          emit(MeetingsError("Couldn't load your meetings. Try again.")),
    );
  }

  Future<void> cancelMeeting(String bookingId) async {
    await _bookings.doc(bookingId).update({'status': 'cancelled'});
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
