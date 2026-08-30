// cubits/notifications/notification_cubit.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// A very small cubit — its only job is to:
// 1. ask the user for notification permission
// 2. get this device's FCM token and save it on their user doc
//    (so a future Cloud Function can look it up and send to it)
// 3. keep that token up to date if it ever changes (rare, but happens)
class NotificationCubit extends Cubit<void> {
  final _messaging = FirebaseMessaging.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  NotificationCubit() : super(null);

  Future<void> setup(String uid) async {
    // iOS/web need this; Android <13 auto-grants, Android 13+ needs it too.
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    final token = await _messaging.getToken();
    if (token != null) {
      await _users.doc(uid).update({'fcmToken': token});
    }

    // If the token rotates later, keep Firestore in sync.
    _messaging.onTokenRefresh.listen((newToken) {
      _users.doc(uid).update({'fcmToken': newToken});
    });

    // Foreground messages: the OS doesn't show a system notification while
    // the app is open, so without this the user would see nothing at all.
    FirebaseMessaging.onMessage.listen((message) {
      // TODO: show something — a SnackBar, an in-app banner, or a local
      // notification (via flutter_local_notifications) if you want it to
      // look/behave exactly like a system push while the app is open.
    });
  }
  
}
