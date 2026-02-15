import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Added
import 'package:firebase_messaging/firebase_messaging.dart'; // Added
import 'models/user_role.dart';
import 'ui/user_dashboard.dart';
import 'ui/home_screen.dart';
import 'services/notification_service.dart';
import 'services/audio_handler.dart';
import 'services/listener_service.dart';

// 1. Background Message Handler (Must be OUTSIDE the class)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print("Background Signal: ${message.data['status']}");

  final listener = ListenerService();
  final audioHandler = AudioServiceHandler();
  const String laptopIp =
      "192.168.190.217"; // Your Laptop IP (Replace with actual)

  if (message.data['status'] == 'start') {
    try {
      // 1. Trigger the local notification wake-up logic if needed
      // 2. Start the WebSocket stream
      await listener.startListening(laptopIp);
      // 3. Backup audio (optional)
      audioHandler.startAzan();
    } catch (e) {
      print("Background Start Error: $e");
    }
  } else if (message.data['status'] == 'stop') {
    // IMPORTANT: Stop the stream when the signal is 'stop'
    listener.stopListening();
    audioHandler.stopAzan();
  }
}

// 2. The SINGLE main function
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Start the background listener
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Start the foreground notification service
  await NotificationService().init();

  runApp(MasjidApp());
}

class MasjidApp extends StatefulWidget {
  const MasjidApp({super.key});

  @override
  _MasjidAppState createState() => _MasjidAppState();
}

class _MasjidAppState extends State<MasjidApp> {
  // Initial role is listener
  UserRole currentRole = UserRole.listener;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Cleaner UI
      theme: ThemeData.dark(),
      home: Scaffold(
        appBar: AppBar(
          title: const Text("Masjid Al-Noor"),
          actions: [
            TextButton(
              onPressed: () => setState(
                () => currentRole = currentRole == UserRole.muezzin
                    ? UserRole.listener
                    : UserRole.muezzin,
              ),
              child: const Text(
                "Switch Role",
                style: TextStyle(color: Colors.cyan),
              ),
            ),
          ],
        ),
        // Switch between Muezzin view and Listener view
        body: currentRole == UserRole.muezzin ? HomeScreen() : UserDashboard(),
      ),
    );
  }
}
