import 'package:flutter/material.dart';

class MuezzinDashboard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Muezzin Control Panel",
          style: TextStyle(fontSize: 22, color: Colors.cyan),
        ),
        SizedBox(height: 50),
        // The Big Broadcast Button
        GestureDetector(
          onTap: () => print("Starting Broadcast..."),
          child: CircleAvatar(
            radius: 80,
            backgroundColor: Colors.redAccent,
            child: Icon(Icons.mic, size: 50, color: Colors.white),
          ),
        ),
        SizedBox(height: 20),
        Text("TAP TO START AZAN", style: TextStyle(color: Colors.white60)),
      ],
    );
  }
}
