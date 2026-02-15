// import 'package:record/record.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class MuezzinService {
//   final AudioRecorder _audioRecorder = AudioRecorder();
//   final String _serverUrl = "http://YOUR_SERVER_IP:3000/broadcast";

//   // 1. Send Signal to Wake Everyone Up via your Node.js Server
//   Future<void> toggleAzan(bool start) async {
//     final response = await http.post(
//       Uri.parse(_serverUrl),
//       headers: {"Content-Type": "application/json"},
//       body: jsonEncode({"action": start ? "start" : "stop"}),
//     );

//     if (response.statusCode == 200) {
//       if (start) {
//         _startStreaming();
//       } else {
//         _stopStreaming();
//       }
//     }
//   }

//   // 2. Start Microphone Stream
//   Future<void> _startStreaming() async {
//     if (await _audioRecorder.hasPermission()) {
//       // Use PCM format for easy streaming
//       final stream = await _audioRecorder.startStream(
//         const RecordConfig(
//           encoder: AudioEncoder.pcm16bits,
//           sampleRate: 44100,
//           numChannels: 1,
//         ),
//       );

//       // This is where you will pipe the stream to your server
//       stream.listen((data) {
//         // Send raw audio data to the server via WebSocket or POST
//         // For now, we'll focus on the trigger logic
//         print("Streaming ${data.length} bytes of audio...");
//       });
//     }
//   }

//   Future<void> _stopStreaming() async {
//     await _audioRecorder.stop();
//   }
// }
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class MuezzinService {
  final AudioRecorder _audioRecorder = AudioRecorder();
  WebSocketChannel? _channel;

  // Replace with your laptop's actual IP
  final String baseUrl = "192.168.190.91";

  Future<void> toggleAzan(bool start) async {
    if (start) {
      // STEP 1: Tell the server to send FCM notifications
      try {
        await http.post(
          Uri.parse('http://$baseUrl:3000/broadcast'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({"action": "start"}),
        );
      } catch (e) {
        print("FCM Trigger Failed: $e");
      }

      // STEP 2: Connect for Audio Streaming
      _channel = WebSocketChannel.connect(Uri.parse('ws://$baseUrl:8080'));

      if (await _audioRecorder.hasPermission()) {
        final stream = await _audioRecorder.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 16000,
            numChannels: 1,
          ),
        );

        stream.listen((data) {
          _channel?.sink.add(data);
        });
      }
    } else {
      // Stop logic
      await http.post(
        Uri.parse('http://$baseUrl:3000/broadcast'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"action": "stop"}),
      );
      await _audioRecorder.stop();
      _channel?.sink.close();
      _channel = null;
    }
  }
}
