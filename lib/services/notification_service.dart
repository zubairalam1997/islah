import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'audio_handler.dart';
import 'listener_service.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final AudioServiceHandler _audioHandler = AudioServiceHandler();
  final ListenerService _listenerService = ListenerService();
  final String serverIp = "192.168.190.91"; // Your Laptop IP

  // Create a local notifications instance
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Request Permissions
    await _fcm.requestPermission(alert: true, sound: true, criticalAlert: true);

    // 2. Setup Android Notification Channel (Required for High Priority)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'azan_channel', // Match this ID in your server.js
      'Azan Alerts',
      description: 'Used for live Masjid Azan broadcasts',
      importance: Importance.max,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // 3. Subscribe to the topic
    await _fcm.subscribeToTopic("azan_listeners");

    // 4. Foreground Listener
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("🔔 Signal received in foreground: ${message.data}");
      if (message.data['status'] != null) {
        _handleAzanSignal(message.data['status']);
      }
    });
  }

  // Logic to play/stop audio based on signal
  //   void _handleAzanSignal(String status) {
  //     if (status == 'start') {
  //       _audioHandler.startAzan();
  //     } else if (status == 'stop') {
  //       _audioHandler.stopAzan();
  //     }
  //   }
  // }

  void _handleAzanSignal(String status) async {
    if (status == 'start') {
      // Define High-Priority details that wake the screen
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'azan_channel',
            'Azan Alerts',
            importance: Importance.max,
            priority: Priority.high,
            fullScreenIntent: true, // THIS WAKES THE SCREEN
            category: AndroidNotificationCategory
                .alarm, // Tells Android it's an alarm
          );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      // Show a local notification to trigger the wake-up
      await _localNotifications.show(
        1,
        '🕌 Masjid Al-Noor',
        'Live Azan is starting...',
        platformDetails,
      );
      _listenerService.startListening(serverIp);
      _audioHandler.startAzan();
    } else {
      _listenerService.stopListening();
      _audioHandler.stopAzan();
    }
  }
}
