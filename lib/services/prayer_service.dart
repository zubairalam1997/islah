import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart';

class PrayerService {
  // Coordinates for Rudrapur, Uttarakhand
  final double latitude = 28.9774;
  final double longitude = 79.4124;

  Map<String, String> getTimesForToday() {
    final myCoordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.karachi.getParameters(); // Common in India
    params.madhab = Madhab.hanafi; // Common in Uttarakhand

    final date = DateTime.now();
    final prayerTimes = PrayerTimes.today(myCoordinates, params);

    return {
      "Fajr": DateFormat.jm().format(prayerTimes.fajr),
      "Sunrise": DateFormat.jm().format(prayerTimes.sunrise),
      "Dhuhr": DateFormat.jm().format(prayerTimes.dhuhr),
      "Asr": DateFormat.jm().format(prayerTimes.asr),
      "Maghrib": DateFormat.jm().format(prayerTimes.maghrib),
      "Isha": DateFormat.jm().format(prayerTimes.isha),
    };
  }

  String getNextPrayerName() {
    final myCoordinates = Coordinates(latitude, longitude);
    final params = CalculationMethod.karachi.getParameters();
    params.madhab = Madhab.hanafi;

    final prayerTimes = PrayerTimes.today(myCoordinates, params);
    return _mapPrayerToString(prayerTimes.nextPrayer());
  }

  String _mapPrayerToString(Prayer prayer) {
    switch (prayer) {
      case Prayer.fajr:
        return "Fajr";
      case Prayer.sunrise:
        return "Sunrise";
      case Prayer.dhuhr:
        return "Dhuhr";
      case Prayer.asr:
        return "Asr";
      case Prayer.maghrib:
        return "Maghrib";
      case Prayer.isha:
        return "Isha";
      default:
        return "Fajr (Tomorrow)";
    }
  }

  DateTime? getNextPrayerTime() {
    try {
      final myCoordinates = Coordinates(latitude, longitude);
      final params = CalculationMethod.karachi.getParameters();
      params.madhab = Madhab.hanafi;

      final prayerTimes = PrayerTimes.today(myCoordinates, params);
      final nextPrayer = prayerTimes.nextPrayer();

      // Map the prayer enum to the actual DateTime
      switch (nextPrayer) {
        case Prayer.fajr:
          return prayerTimes.fajr;
        case Prayer.sunrise:
          return prayerTimes.sunrise;
        case Prayer.dhuhr:
          return prayerTimes.dhuhr;
        case Prayer.asr:
          return prayerTimes.asr;
        case Prayer.maghrib:
          return prayerTimes.maghrib;
        case Prayer.isha:
          return prayerTimes.isha;
        default:
          return null;
      }
    } catch (e) {
      print('Error getting next prayer time: $e');
      return null;
    }
  }

  Duration getTimeRemainingUntilNextPrayer() {
    final nextPrayerTime = getNextPrayerTime();
    final now = DateTime.now();

    if (nextPrayerTime == null) {
      // If no next prayer today, return time until tomorrow's Fajr
      final tomorrow = now.add(Duration(days: 1));
      final tomorrowMidnight = DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        5,
        0,
      );
      return tomorrowMidnight.difference(now);
    }

    return nextPrayerTime.difference(now);
  }

  String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}
