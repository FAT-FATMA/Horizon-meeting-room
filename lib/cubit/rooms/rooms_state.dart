// cubits/rooms/rooms_state.dart
import '../../models/room_model.dart';

abstract class RoomsState {}

class RoomsInitial extends RoomsState {}

class RoomsLoading extends RoomsState {}

class RoomsLoaded extends RoomsState {
  final List<RoomAvailability> rooms;
  // The best-fit available room, if any — used for the "Recommended" banner
  final RoomModel? recommended;

  RoomsLoaded({required this.rooms, this.recommended});

  int get availableCount => rooms.where((r) => r.isAvailable).length;
}

class RoomsError extends RoomsState {
  final String message;
  RoomsError(this.message);
}