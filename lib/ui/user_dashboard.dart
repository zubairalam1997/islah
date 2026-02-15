import 'package:flutter/material.dart';
import 'dart:async';
import '../services/prayer_service.dart';
import './widgets/sound_wave.dart';

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final PrayerService _prayerService = PrayerService();
  late Map<String, String> _times;
  late String _nextPrayer;
  late String _timeRemaining;
  late Timer _countdownTimer;
  bool isLive = true;

  @override
  void initState() {
    super.initState();
    _times = _prayerService.getTimesForToday();
    _nextPrayer = _prayerService.getNextPrayerName();
    _updateTimeRemaining();

    // Update countdown every second
    _countdownTimer = Timer.periodic(Duration(seconds: 1), (_) {
      if (mounted) {
        _updateTimeRemaining();
      }
    });
  }

  void _updateTimeRemaining() {
    final duration = _prayerService.getTimeRemainingUntilNextPrayer();
    if (mounted) {
      setState(() {
        _timeRemaining = _prayerService.formatDuration(duration);
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(padding: EdgeInsets.all(16), child: _buildMasjidHero()),
          // Real countdown logic
          _buildNextPrayerCard(_nextPrayer),
          Padding(padding: EdgeInsets.all(20), child: _buildTimetable(_times)),
        ],
      ),
    );
  }
  // Inside your UserDashboard build method, above the MasjidHero:

  Widget _buildOngoingAzanStatus(bool isLive) {
    if (!isLive) return SizedBox.shrink(); // Hide if not live

    return Container(
      margin: EdgeInsets.fromLTRB(20, 10, 20, 0),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.redAccent.withOpacity(0.5), width: 1),
      ),
      child: Row(
        children: [
          // 1. Pulsing Red Dot
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.redAccent,
            ),
          ),
          SizedBox(width: 15),

          // 2. Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AZAN IS ONGOING",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  "Listening Live from Al-Noor",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),

          // 3. The Animated Waveform
          SoundWaveWidget(),
        ],
      ),
    );
  }

  Widget _buildMasjidHero() {
    final today = DateTime.now();
    final englishDate = '${today.day}/${today.month}/${today.year}';
    final hijriDate = _getHijriDate(today);

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Masjid Al-Noor',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on, color: Colors.cyan, size: 18),
              SizedBox(width: 6),
              Text(
                'Rudrapur, Uttarakhand',
                style: TextStyle(fontSize: 14, color: Colors.cyan),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'English Date',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    englishDate,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hijri Date',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    hijriDate,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getHijriDate(DateTime gregorianDate) {
    int g_y = gregorianDate.year;
    int g_m = gregorianDate.month;
    int g_d = gregorianDate.day;

    double jd =
        (1461 * (g_y + 4800 + ((g_m - 14) / 12).floor())) / 4 +
        (367 * (g_m - 2 - 12 * ((g_m - 14) / 12).floor())) / 12 -
        (3 * (((g_y + 4900 + ((g_m - 14) / 12).floor()) / 100).floor())) / 4 +
        g_d -
        32045;

    int l = (jd + 0.5).floor() + 1948440 - 385;
    int n = (4 * l + 3) ~/ 1461;
    l = l - (1461 * n) ~/ 4;
    int i = (4 * l + 3) ~/ 365;
    l = l - (365 * i) ~/ 4;
    int h_d = l + 1;
    int h_m = (((5 * i) + 2) ~/ 153) + 1;
    int h_y = (4 * n) + i - 4716;

    if (h_m > 12) {
      h_m = h_m - 12;
      h_y = h_y + 1;
    }

    return '$h_d/${h_m.toString().padLeft(2, '0')}/$h_y';
  }

  Widget _buildNextPrayerCard(String prayerName) {
    return Container(
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.cyan, width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer, color: Colors.cyan, size: 24),
              SizedBox(width: 12),
              Text(
                _timeRemaining,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            'Next Prayer: $prayerName',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _prayerRow(String name, String time, bool isActive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(name), Text(time)],
    );
  }

  Widget _buildTimetable(Map<String, String> times) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: times.entries.map((entry) {
          bool isActive = entry.key == _nextPrayer;
          return _prayerRow(entry.key, entry.value, isActive);
        }).toList(),
      ),
    );
  }

  SoundWaveWidget() {}
}
