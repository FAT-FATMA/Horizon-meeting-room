// models/room_model.dart
class RoomModel {
  final String id;
  final String name;
  final int capacity;
  final int floor;
  final List<String> equipment;

  RoomModel({
    required this.id,
    required this.name,
    required this.capacity,
    required this.floor,
    required this.equipment,
  });

  factory RoomModel.fromMap(String id, Map<String, dynamic> map) {
    return RoomModel(
      id: id,
      name: map['name'] ?? '',
      capacity: map['capacity'] ?? 0,
      floor: map['floor'] ?? 0,
      equipment: List<String>.from(map['equipment'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'capacity': capacity,
      'floor': floor,
      'equipment': equipment,
    };
  }
}

// A room combined with whether it's free for the slot the user picked —
// this is what the Available Rooms screen actually displays.
class RoomAvailability {
  final RoomModel room;
  final bool isAvailable;

  RoomAvailability({required this.room, required this.isAvailable});
}
