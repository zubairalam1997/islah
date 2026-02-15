import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class LiveAzanPlayer extends StatefulWidget {
  final VoidCallback onToggle;
  final bool isPlaying;

  const LiveAzanPlayer({required this.onToggle, required this.isPlaying});

  @override
  _LiveAzanPlayerState createState() => _LiveAzanPlayerState();
}

class _LiveAzanPlayerState extends State<LiveAzanPlayer>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  final List<int> _durations = [450, 600, 520, 700, 480];

  @override
  void initState() {
    super.initState();
    _controllers = _durations.map((duration) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: duration),
      )..repeat(reverse: true);
    }).toList();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // The Sound Wave (Only animates if widget.isPlaying is true)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: _controllers.map((controller) {
            return AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                double height = widget.isPlaying
                    ? (10 + (controller.value * 20))
                    : 4.0;
                return Container(
                  width: 4,
                  height: height,
                  margin: EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: widget.isPlaying
                        ? Colors.cyanAccent
                        : Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              },
            );
          }).toList(),
        ),
        SizedBox(width: 15),
        // Mute/Pause Toggle Button
        GestureDetector(
          onTap: widget.onToggle,
          child: CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white10,
            child: Icon(
              widget.isPlaying ? Icons.volume_up : Icons.volume_off,
              color: widget.isPlaying ? Colors.cyanAccent : Colors.white60,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }
}
// ...existing code...

@Preview(name: 'Live Azan Card')
Widget previewAzanCard() {
  return Material(
    color: Color(0xFF0F172A),
    child: Center(child: LiveAzanPlayer(isPlaying: true, onToggle: () {})),
  );
}
