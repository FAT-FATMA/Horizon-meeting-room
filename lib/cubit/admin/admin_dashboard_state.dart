import '../../models/room_model.dart';

abstract class AdminDashboardState {}

class AdminDashboardInitial extends AdminDashboardState {}

class AdminDashboardLoading extends AdminDashboardState {}

class AdminDashboardLoaded extends AdminDashboardState {
  final List<RoomModel> rooms;
  final int totalRooms;
  final int roomsOccupiedNow;
  final int meetingsTodayCount;
  final int cancelledTodayCount;

  AdminDashboardLoaded({
    required this.rooms,
    required this.totalRooms,
    required this.roomsOccupiedNow,
    required this.meetingsTodayCount,
    required this.cancelledTodayCount,
  });

  int get roomsAvailableNow => (totalRooms - roomsOccupiedNow).clamp(0, totalRooms);
}

class AdminDashboardError extends AdminDashboardState {
  final String message;
  AdminDashboardError(this.message);
}