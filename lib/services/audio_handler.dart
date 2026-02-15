// import 'package:audio_session/audio_session.dart';
// import 'package:just_audio/just_audio.dart';

// class AudioServiceHandler {
//   final AudioPlayer _player = AudioPlayer();

//   Future<void> initAudioSession() async {
//     final session = await AudioSession.instance;
//     await session.configure(
//       const AudioSessionConfiguration(
//         avAudioSessionCategory:
//             AVAudioSessionCategory.playback, // Bypasses iOS Silent Switch
//         avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.duckOthers,
//         androidAudioAttributes: AndroidAudioAttributes(
//           contentType: AndroidAudioContentType.music,
//           usage: AndroidAudioUsage.media, // Uses Media volume, not Ringer
//         ),
//         androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransient,
//       ),
//     );
//   }

//   Future<void> startStreaming(String url) async {
//     try {
//       await _player.setUrl(url);
//       _player.play();
//     } catch (e) {
//       print("Streaming Error: $e");
//     }
//   }

//   void stopStreaming() => _player.stop();
// }
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

class AudioServiceHandler {
  final AudioPlayer _player = AudioPlayer();

  // Replace this with your actual Node.js streaming URL later
  final String liveStreamUrl = "http://192.168.190.91:8000/live";

  Future<void> initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.duckOthers,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransient,
      ),
    );
  }

  // Merged method: It initializes the session AND starts the stream
  Future<void> startAzan() async {
    try {
      await initAudioSession(); // Ensures silent mode is bypassed
      await _player.setUrl(liveStreamUrl);
      _player.play();
      print("Azan Stream Started");
    } catch (e) {
      print("Streaming Error: $e");
    }
  }

  void stopAzan() {
    _player.stop();
    print("Azan Stream Stopped");
  }
}
