import Foundation

/// One obligatory prayer from the Flutter-written `prayer_widget` JSON.
struct CarPrayer: Decodable {
  let key: String?
  let name: String
  let time: Double
  let end: Double?

  var date: Date { Date(timeIntervalSince1970: time / 1000) }
}

struct CarRamadanFast: Decodable {
  let title: String
  let since: Double
  let imsak: Double
  let fajr: Double
  let iftar: Double

  var sinceDate: Date { Date(timeIntervalSince1970: since / 1000) }
  var imsakDate: Date { Date(timeIntervalSince1970: imsak / 1000) }
  var fajrDate: Date { Date(timeIntervalSince1970: fajr / 1000) }
  var iftarDate: Date { Date(timeIntervalSince1970: iftar / 1000) }
}

struct CarRamadanData: Decodable {
  let fasts: [CarRamadanFast]
  let until: Double?
  let title: String
  let untilImsak: String
  let untilIftar: String
  let imsak: String
  let fajr: String
  let maghrib: String
  let next: String?
  let nextStart: Double?
}

/// Shared App Group payload for CarPlay (same key as WidgetKit).
struct PrayerScheduleCache: Decodable {
  let prayers: [CarPrayer]
  let earlier: [CarPrayer]?
  let location: String
  let locale: String
  let title: String
  let today: String?
  let refresh: String
  let ramadan: CarRamadanData?

  static var appGroup: String { BedugAppGroup.id }
  static let key = "prayer_widget"

  static func load() -> PrayerScheduleCache? {
    guard let text = UserDefaults(suiteName: appGroup)?.string(forKey: key),
          let bytes = text.data(using: .utf8)
    else { return nil }
    return try? JSONDecoder().decode(Self.self, from: bytes)
  }

  var localeIdentifier: Locale { Locale(identifier: locale.isEmpty ? "id" : locale) }

  var todayLabel: String { today?.isEmpty == false ? today! : title }

  func next(at date: Date = .now) -> CarPrayer? {
    prayers.first { $0.date > date }
  }

  /// Passed and upcoming prayers on the next prayer's civil day.
  func day(at date: Date = .now) -> [CarPrayer] {
    guard let next = next(at: date) else {
      return (earlier ?? []).filter { Calendar.current.isDate($0.date, inSameDayAs: date) }
        .sorted { $0.date < $1.date }
    }
    return ((earlier ?? []) + prayers)
      .filter { Calendar.current.isDate($0.date, inSameDayAs: next.date) }
      .sorted { $0.date < $1.date }
  }

  func countdownText(to prayer: CarPrayer, from date: Date = .now) -> String {
    let total = max(0, Int(prayer.date.timeIntervalSince(date)))
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let seconds = total % 60
    if hours > 0 {
      return String(format: "%d:%02d:%02d", hours, minutes, seconds)
    }
    return String(format: "%02d:%02d", minutes, seconds)
  }

  func formatTime(_ date: Date) -> String {
    date.formatted(Date.FormatStyle(date: .omitted, time: .shortened).locale(localeIdentifier))
  }

  struct RamadanPhase {
    let title: String
    let label: String
    let detail: String
    let target: Date
  }

  func ramadanPhase(at date: Date = .now) -> RamadanPhase? {
    guard let ramadan else { return nil }
    for fast in ramadan.fasts {
      if fast.sinceDate <= date && date < fast.imsakDate {
        return RamadanPhase(
          title: fast.title,
          label: ramadan.untilImsak,
          detail: "\(ramadan.imsak) \(formatTime(fast.imsakDate)) · \(ramadan.fajr) \(formatTime(fast.fajrDate))",
          target: fast.imsakDate
        )
      }
      if fast.imsakDate <= date && date < fast.iftarDate {
        return RamadanPhase(
          title: fast.title,
          label: ramadan.untilIftar,
          detail: "\(ramadan.maghrib) \(formatTime(fast.iftarDate))",
          target: fast.iftarDate
        )
      }
    }
    return nil
  }

  func ramadanMessage(at date: Date = .now) -> String? {
    guard let ramadan, ramadanPhase(at: date) == nil else { return nil }
    let expired = ramadan.until.map { date >= Date(timeIntervalSince1970: $0 / 1000) } ?? true
    guard let next = ramadan.next, let start = ramadan.nextStart, !expired else {
      return refresh
    }
    let formatted = Date(timeIntervalSince1970: start / 1000)
      .formatted(Date.FormatStyle(date: .long, time: .omitted).locale(localeIdentifier))
    return next.replacingOccurrences(of: "{date}", with: formatted)
  }

  /// True when Ramadan chrome should appear (active phase or an upcoming-message).
  func showsRamadan(at date: Date = .now) -> Bool {
    ramadan != nil && (ramadanPhase(at: date) != nil || ramadanMessage(at: date) != nil)
  }
}
