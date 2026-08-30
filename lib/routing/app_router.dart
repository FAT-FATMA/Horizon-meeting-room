// import 'package:flutter/material.dart';
// import 'package:horizon_meeting_room/screens/auth/auth_gate.dart';
// import 'package:horizon_meeting_room/screens/auth/login_screen.dart';
// import 'package:horizon_meeting_room/screens/auth/signup_screen.dart';
// import 'package:horizon_meeting_room/screens/employee/book_meeting_screen.dart';
// import 'package:horizon_meeting_room/screens/employee/home_screen.dart';
// import 'package:horizon_meeting_room/screens/employee/my_meetings_screen.dart';
// import 'package:horizon_meeting_room/screens/employee/profile_screen.dart';

// class AppRoutes {
//   // Auth screens
//   static const String login = '/login';
//   static const String signup = '/signup';
//   static const String authGate = '/auth-gate';
//   // Main screens
//   static const String home = '/home';
//   static const String myMeetings = '/my-meetings';
//   static const String profile = '/profile';

//   // Booking flow
//   static const String bookMeeting = '/book-meeting';
//   static const String availableRooms = '/available-rooms';
//   static const String confirmBooking = '/confirm-booking';
//   static const String bookingSuccess = '/booking-success';
// }

// class AppRouter {
//   static Route<dynamic> onGenerateRoute(RouteSettings settings) {
//     switch (settings.name) {
//       case AppRoutes.authGate:
//         return MaterialPageRoute(
//           builder: (_) => const AuthGate(),
//         );
//         case AppRoutes.login:
//         return MaterialPageRoute(
//           builder: (_) =>  LoginScreen(),
//         );

//       case AppRoutes.signup:
//         return MaterialPageRoute(
//           builder: (_) =>  SignupScreen(),
//         );
//       case AppRoutes.home:
//         return MaterialPageRoute(
//           builder: (_) => const HomeScreen(),
//         );

//       case AppRoutes.myMeetings:
//         return MaterialPageRoute(
//           builder: (_) => const MyMeetingsScreen(),
//         );

//       case AppRoutes.profile:
//         return MaterialPageRoute(
//           builder: (_) => const ProfileScreen(),
//         );

//       case AppRoutes.bookMeeting:
//         return MaterialPageRoute(
//           builder: (_) => const BookMeetingScreen(),
//         );

//       // case AppRoutes.availableRooms:
//       //   return MaterialPageRoute(
//       //     builder: (_) => const AvailableRoomsScreen(date: , startHour: '', durationHours: '', attendees: '',),
//       //   );

//       // case AppRoutes.confirmBooking:
//       //   return MaterialPageRoute(
//       //     builder: (_) => const ConfirmBookingScreen(room: , date: , startHour: , durationHours: , attendees: ,),
//       //   );

//       // case AppRoutes.bookingSuccess:
//       //   return MaterialPageRoute(
//       //     builder: (_) => const BookingSuccessScreen(),
//       //   );

//       default:
//         return MaterialPageRoute(
//           builder: (_) => const Scaffold(
//             body: Center(
//               child: Text('Route not found'),
//             ),
//           ),
//         );
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:horizon_meeting_room/screens/admin/add_edit_room_screen.dart';
import 'package:horizon_meeting_room/screens/admin/admin_dashboard_screen.dart';
import 'package:horizon_meeting_room/screens/admin/all_bookings_screen.dart';
import 'package:horizon_meeting_room/screens/admin/manage_users_screen.dart';

import 'package:horizon_meeting_room/screens/auth/auth_gate.dart';
import 'package:horizon_meeting_room/screens/auth/login_screen.dart';
import 'package:horizon_meeting_room/screens/auth/signup_screen.dart';

import 'package:horizon_meeting_room/screens/employee/book_meeting_screen.dart';
import 'package:horizon_meeting_room/screens/employee/home_screen.dart';
import 'package:horizon_meeting_room/screens/employee/my_meetings_screen.dart';
import 'package:horizon_meeting_room/screens/employee/profile_screen.dart';
import 'package:horizon_meeting_room/screens/employee/splash_screen.dart';

class AppRoutes {
  // Auth
  static const String authGate = '/';
  static const String login = '/login';
  static const String signup = '/signup';

  // Main
  static const String home = '/home';
  static const String myMeetings = '/my-meetings';
  static const String profile = '/profile';
  static const String dashboard = '/admin-dashboard';
  static const String splash = '/splash';

  // Booking
  static const String bookMeeting = '/book-meeting';
  static const String allbookings = '/all-bookings';

  //rooms
  static const String addEditRoom = '/add-edit-room';
  static const String availableRooms = '/available-rooms';
  static const String confirmBooking = '/confirm-booking';

  //users
  static const String manageUsers = '/manage-users';
}

class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.authGate:
        return MaterialPageRoute(builder: (_) => const AuthGate());

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case AppRoutes.signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());

      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case AppRoutes.myMeetings:
        return MaterialPageRoute(builder: (_) => const MyMeetingsScreen());

      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case AppRoutes.bookMeeting:
        return MaterialPageRoute(builder: (_) => const BookMeetingScreen());

      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());

      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case AppRoutes.allbookings:
        return MaterialPageRoute(builder: (_) => const AllBookingsScreen());

      case AppRoutes.addEditRoom:
        return MaterialPageRoute(builder: (_) => const AddEditRoomScreen());

      case AppRoutes.manageUsers:
        return MaterialPageRoute(builder: (_) => const ManageUsersScreen());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Route not found'))),
        );
    }
  }
}
