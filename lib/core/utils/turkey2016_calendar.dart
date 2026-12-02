import 'lunar_astronomy.dart';

/// Turkey 2016 / Istanbul unified-calendar visibility: geocentric elongation
/// ≥ 8° and geocentric moon altitude ≥ 5° at sunset. Shared by KHGT
/// (Muhammadiyah) and Diyanet; they differ only on when the month may start.
const _minAltitude = 5.0, _minElongation = 8.0;

/// Julian day of the new moon that begins Muharram 1421 (same epoch as
/// [mabimsMonthStart]).
const _muharram1421NewMoon = 2451550.09766 + 3 * synodicMonth;

/// Wellington, New Zealand — the far-east dawn check for Diyanet / KHGT PKG2.
const _wellingtonLat = -41.2865, _wellingtonLon = 174.7762;

final _khgtStarts = <int, DateTime>{};
final _diyanetStarts = <int, DateTime>{};

/// First Gregorian day (UTC midnight) of Hijri [month]/[year] under KHGT:
/// criteria met somewhere with sunset before 00:00 UTC (PKG1), or else on
/// Americas mainland with conjunction before Wellington dawn (PKG2).
DateTime khgtMonthStart(int year, int month) {
  final index = (year - 1) * 12 + month - 1;
  return _khgtStarts[index] ??= _monthStart(index, diyanet: false);
}

/// First Gregorian day (UTC midnight) of Hijri [month]/[year] under Diyanet's
/// unified calendar: criteria on Americas mainland and conjunction before
/// Wellington dawn.
DateTime diyanetMonthStart(int year, int month) {
  final index = (year - 1) * 12 + month - 1;
  return _diyanetStarts[index] ??= _monthStart(index, diyanet: true);
}

DateTime _monthStart(int index, {required bool diyanet}) {
  const muharram1421 = 1420 * 12;
  final conjunction = conjunctionNear(
    _muharram1421NewMoon + (index - muharram1421) * synodicMonth,
  );
  final conjTime = dateTimeOfJulianDay(conjunction);

  // Start on the civil date of conjunction (UTC); walk evenings after it.
  var evening = DateTime.utc(conjTime.year, conjTime.month, conjTime.day);
  for (var step = 0; step < 4; step++) {
    final scan = _scanEvening(evening, conjunction);
    if (scan == null) {
      evening = DateTime.utc(evening.year, evening.month, evening.day + 1);
      continue;
    }
    // Month would start the day after this evening; NZ dawn gate is that
    // start day's dawn in Wellington.
    final startDay = DateTime.utc(evening.year, evening.month, evening.day + 1);
    final conjBeforeNzDawn = conjunction < _wellingtonDawn(startDay);
    final ok = diyanet
        ? (scan.onAmericas && conjBeforeNzDawn)
        : (scan.beforeMidnightUtc || (scan.onAmericas && conjBeforeNzDawn));
    if (ok) return startDay;
    evening = DateTime.utc(evening.year, evening.month, evening.day + 1);
  }
  // If the grid never hits (polar edge cases), start two days after
  // conjunction — same order of magnitude as a 30-day istikmal.
  return DateTime.utc(conjTime.year, conjTime.month, conjTime.day + 2);
}

class _Scan {
  final bool beforeMidnightUtc;
  final bool onAmericas;

  const _Scan({required this.beforeMidnightUtc, required this.onAmericas});
}

/// Whether any sampled sunset on civil date [evening] meets Turkey 2016
/// after [conjunction]. Returns null when none do.
_Scan? _scanEvening(DateTime evening, double conjunction) {
  var beforeMidnight = false;
  var onAmericas = false;
  var any = false;

  // Coarse global grid; density is enough for published KHGT/Diyanet anchors.
  for (var lat = -60.0; lat <= 60.0; lat += 5) {
    for (var lon = -180.0; lon < 180.0; lon += 10) {
      // 18:30 on this civil date, expressed roughly in UT at [lon].
      final guess =
          julianDay(
            DateTime.utc(evening.year, evening.month, evening.day, 18, 30),
          ) -
          lon / 15 / 24;
      final sunset = sunsetNear(guess, lat, lon);
      if (sunset <= conjunction) continue;
      final sky = SunMoon.at(sunset);
      if (sky.elongation < _minElongation) continue;
      if (sky.moonGeocentricAltitude(lat, lon) < _minAltitude) continue;

      any = true;
      final sunsetUtc = dateTimeOfJulianDay(sunset);
      // Eastern-hemisphere evenings fall on the same UTC calendar day;
      // Americas evenings spill past 00:00 UTC into the next day.
      if (sunsetUtc.year == evening.year &&
          sunsetUtc.month == evening.month &&
          sunsetUtc.day == evening.day) {
        beforeMidnight = true;
      }
      if (_onAmericasMainland(lat, lon)) onAmericas = true;
    }
  }
  if (!any) return null;
  return _Scan(beforeMidnightUtc: beforeMidnight, onAmericas: onAmericas);
}

/// Astronomical dawn (sun −18°) at Wellington on civil [day] (UTC date
/// components treated as the local Wellington calendar date).
double _wellingtonDawn(DateTime day) {
  final guess =
      julianDay(DateTime.utc(day.year, day.month, day.day, 5)) -
      _wellingtonLon / 15 / 24;
  return dawnNear(guess, _wellingtonLat, _wellingtonLon);
}

/// Rough continental Americas (land). West of about −130° is Pacific ocean
/// (Diyanet rejected ocean-only visibility for Ramadan 1447); east of about
/// −35° at mid-latitudes is the Atlantic.
bool _onAmericasMainland(double lat, double lon) {
  // South America (approx. Pacific coast to Brazilian/Argentine Atlantic).
  if (lat >= -56 && lat <= 12 && lon >= -82 && lon <= -35) {
    // South Atlantic east of the cone.
    if (lat < -40 && lon > -62) return false;
    return true;
  }
  // North and Central America; west edge ≈ US/Canada Pacific coast (−130),
  // so Alaska/Aleutian ocean points do not count.
  if (lat >= 7 && lat <= 72 && lon >= -130 && lon <= -52) return true;
  return false;
}
