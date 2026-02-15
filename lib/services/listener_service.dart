// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';

// class ListenerService {
//   WebSocketChannel? _channel;
//   bool _isListening = false;

//   Future<void> startListening(String serverIp) async {
//     if (_isListening) return;

//     // 1. Initialize the player for the same format as Muezzin (16kHz, Mono)
//     await FlutterPcmSound.setup(sampleRate: 16000, channelCount: 1);
//    await FlutterPcmSound.setLogLevel(LogLevel.none);
// // Or use LogLevel.error if you want to see only critical issues

//     // 2. Connect to the Audio Stream
//     _channel = WebSocketChannel.connect(Uri.parse('ws://$serverIp:8080'));
//     _isListening = true;

//     // 3. Listen for bytes and feed them to the speaker
//     _channel!.stream.listen(
//       (data) {
//         // 'data' is the raw audio chunk from the Muezzin
//         FlutterPcmSound.feed(data);
//         FlutterPcmSound.play();
//       },
//       onDone: stopListening,
//       onError: (e) => stopListening(),
//     );
//   }

//   void stopListening() {
//     _channel?.sink.close();
//     FlutterPcmSound.stop();
//     _isListening = false;
//   }
// }
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter_pcm_sound/flutter_pcm_sound.dart';

class ListenerService {
  WebSocketChannel? _channel;
  bool _isListening = false;

  Future<void> startListening(String serverIp) async {
    if (_isListening) return;

    try {
      // Initialize the player
      await FlutterPcmSound.setup(sampleRate: 16000, channelCount: 1);

      // FIXED LINE:
      await FlutterPcmSound.setLogLevel(LogLevel.none);

      _channel = WebSocketChannel.connect(Uri.parse('ws://$serverIp:8080'));
      _isListening = true;

      _channel!.stream.listen(
        (data) {
          FlutterPcmSound.feed(data);
          FlutterPcmSound.play();
        },
        onDone: stopListening,
        onError: (e) => stopListening(),
      );

      print("📡 Connected to audio stream");
    } catch (e) {
      print("❌ Listener Error: $e");
      stopListening();
    }
  }

  void stopListening() {
    _channel?.sink.close();
    FlutterPcmSound.stop();
    _isListening = false;
    print("🔌 Disconnected from audio stream");
  }
}
