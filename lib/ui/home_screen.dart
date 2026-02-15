import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../services/audio_handler.dart';
import '../services/muezzin_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioServiceHandler _audioHandler =
      AudioServiceHandler(); //Since this is the Muezzin's screen, they usually don't need to listen to the stream (it would cause a loud echo/feedback if their mic picks up their own speaker).
  bool isLive = false; // Toggle this based on server signal
  bool isOnline = true; // Connection status
  final MuezzinService _muezzinService = MuezzinService();

  @override
  void initState() {
    super.initState();
    _audioHandler.initAudioSession();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0F172A), // Deep Navy
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 40),
                    _buildLiveStatusSection(),
                    SizedBox(height: 40),
                    _buildPrayerTimetable(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Masjid Al-Noor",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                isOnline ? "● Online" : "○ Offline",
                style: TextStyle(
                  color: isOnline ? Colors.cyan : Colors.red,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white60),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
  // Ensure these are defined at the top of your State class

  void _handlePress() {
    setState(() {
      isLive = !isLive;
    });
    _muezzinService.toggleAzan(isLive);
  }

  Widget _buildLiveStatusSection() {
    return Column(
      children: [
        // 1. Wrap the visual stack in a GestureDetector to make it clickable
        GestureDetector(
          onTap: _handlePress,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (isLive)
                const SpinKitRipple(color: Colors.greenAccent, size: 180.0),
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLive ? Colors.green : Colors.grey[800],
                  boxShadow: [
                    if (isLive)
                      BoxShadow(
                        color: Colors.green.withOpacity(0.4),
                        blurRadius: 20,
                      ),
                  ],
                ),
                child: Icon(
                  isLive
                      ? Icons.mic
                      : Icons.mic_off, // Changed to Mic icon for Muezzin
                  size: 50,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          isLive ? "LIVE BROADCAST ACTIVE" : "TAP TO START AZAN",
          style: TextStyle(
            color: isLive ? Colors.greenAccent : Colors.white38,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildPrayerTimetable() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B), // Lighter Navy
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          _prayerRow("Fajr", "05:12 AM", true),
          Divider(color: Colors.white10),
          _prayerRow("Dhuhr", "12:35 PM", false),
          Divider(color: Colors.white10),
          _prayerRow("Asr", "03:50 PM", false),
          Divider(color: Colors.white10),
          _prayerRow("Maghrib", "06:15 PM", false),
          Divider(color: Colors.white10),
          _prayerRow("Isha", "07:40 PM", false),
        ],
      ),
    );
  }

  Widget _prayerRow(String name, String time, bool isNext) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(
              color: isNext ? Colors.cyan : Colors.white,
              fontSize: 18,
              fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: isNext ? Colors.cyan : Colors.white60,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
