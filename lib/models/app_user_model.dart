// models/app_user_model.dart
class AppUserModel {
  final String uid;
  final String name;
  final String email;
  final String position;
  final String role; // "employee" | "admin"

  AppUserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.position,
  });

  factory AppUserModel.fromMap(String uid, Map<String, dynamic> map) {
    // Defensive casts — if a field was ever hand-edited in the Firestore
    // console to the wrong type, this falls back instead of crashing the
    // whole sign-in with a generic "Something went wrong".
    String asString(dynamic value, String fallback) =>
        value is String ? value : fallback;

    return AppUserModel(
      uid: uid,
      name: asString(map['name'], ''),
      email: asString(map['email'], ''),
      position: asString(map['position'], ''),
      role: asString(map['role'], 'employee').toLowerCase(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'name': name, 'email': email, 'role': role, 'position': position};
  }
}
