// models/booking_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String title;
  final String roomId;
  final String roomName;
  final String organizerId;
  final String organizerName;
  final DateTime date;
  final int startHour;
  final int durationHours;
  final int attendees;
  final String notes;
  final String status; // "upcoming" | "cancelled" — the stored, real state

  BookingModel({
    required this.id,
    required this.title,
    required this.roomId,
    required this.roomName,
    required this.organizerId,
    required this.organizerName,
    required this.date,
    required this.startHour,
    required this.durationHours,
    required this.attendees,
    required this.notes,
    required this.status,
  });

  int get endHour => startHour + durationHours;

  // The status the UI should actually show. "cancelled" is a real, stored
  // state — but "completed" isn't stored anywhere; it's just "upcoming"
  // whose end time has already passed. Computing it here means every
  // screen that displays a status badge gets this for free, with no
  // background job needed to flip anything in Firestore.
  String get displayStatus {
    if (status == 'cancelled') return 'cancelled';
    final endsAt = DateTime(date.year, date.month, date.day, endHour);
    if (DateTime.now().isAfter(endsAt)) return 'completed';
    return 'upcoming';
  }

  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    return BookingModel(
      id: id,
      title: map['title'] ?? '',
      roomId: map['roomId'] ?? '',
      roomName: map['roomName'] ?? '',
      organizerId: map['organizerId'] ?? '',
      organizerName: map['organizerName'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      startHour: map['startHour'] ?? 9,
      durationHours: map['durationHours'] ?? 1,
      attendees: map['attendees'] ?? 1,
      notes: map['notes'] ?? '',
      status: map['status'] ?? 'upcoming',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'roomId': roomId,
      'roomName': roomName,
      'organizerId': organizerId,
      'organizerName': organizerName,
      'date': Timestamp.fromDate(date),
      'startHour': startHour,
      'durationHours': durationHours,
      'attendees': attendees,
      'notes': notes,
      'status': status,
    };
  }
}