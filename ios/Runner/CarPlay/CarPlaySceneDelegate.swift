import CarPlay
import UIKit

/// CarPlay Driving Task UI: next prayer, today's times, optional Ramadan.
/// Reads `prayer_widget` from the App Group; no Flutter engine required.
final class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {
  private var interfaceController: CPInterfaceController?
  private var refreshTimer: Timer?
  /// Rebuild the root when the next prayer (or Ramadan phase) ends.
  private var boundaryTimer: Timer?

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didConnect interfaceController: CPInterfaceController
  ) {
    self.interfaceController = interfaceController
    interfaceController.setRootTemplate(buildRoot(), animated: false) { _, _ in }
    startTimers()
  }

  func templateApplicationScene(
    _ templateApplicationScene: CPTemplateApplicationScene,
    didDisconnectInterfaceController interfaceController: CPInterfaceController
  ) {
    stopTimers()
    self.interfaceController = nil
  }

  private func startTimers() {
    stopTimers()
    // Minute ticks keep the countdown readable without hammering the host.
    refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
      self?.reloadRoot()
    }
    scheduleBoundaryReload()
  }

  private func stopTimers() {
    refreshTimer?.invalidate()
    refreshTimer = nil
    boundaryTimer?.invalidate()
    boundaryTimer = nil
  }

  private func scheduleBoundaryReload() {
    boundaryTimer?.invalidate()
    let now = Date.now
    guard let cache = PrayerScheduleCache.load() else { return }
    var deadlines: [Date] = []
    if let next = cache.next(at: now) {
      deadlines.append(next.date)
    }
    if let phase = cache.ramadanPhase(at: now) {
      deadlines.append(phase.target)
    }
    guard let soonest = deadlines.filter({ $0 > now }).min() else { return }
    boundaryTimer = Timer.scheduledTimer(
      withTimeInterval: soonest.timeIntervalSince(now) + 0.5,
      repeats: false
    ) { [weak self] _ in
      self?.reloadRoot()
      self?.scheduleBoundaryReload()
    }
  }

  private func reloadRoot() {
    guard let interfaceController else { return }
    interfaceController.setRootTemplate(buildRoot(), animated: false) { _, _ in }
    scheduleBoundaryReload()
  }

  private func buildRoot() -> CPTemplate {
    let cache = PrayerScheduleCache.load()
    var tabs: [CPTemplate] = [
      buildNextTemplate(cache),
      buildTodayTemplate(cache),
    ]
    if let cache, cache.showsRamadan() {
      tabs.append(buildRamadanTemplate(cache))
    }
    if tabs.count == 1 {
      return tabs[0]
    }
    return CPTabBarTemplate(templates: tabs)
  }

  private func buildNextTemplate(_ cache: PrayerScheduleCache?) -> CPTemplate {
    let title = cache?.title ?? "Bedug"
    let template: CPInformationTemplate
    if let cache, let next = cache.next() {
      var items = [
        CPInformationItem(title: next.name, detail: cache.formatTime(next.date)),
        CPInformationItem(title: cache.countdownText(to: next), detail: nil),
      ]
      if !cache.location.isEmpty {
        items.append(CPInformationItem(title: cache.location, detail: nil))
      }
      template = CPInformationTemplate(
        title: title,
        layout: .leading,
        items: items,
        actions: []
      )
    } else if let cache {
      template = CPInformationTemplate(
        title: title,
        layout: .leading,
        items: [
          CPInformationItem(
            title: cache.refresh,
            detail: cache.location.isEmpty ? nil : cache.location
          ),
        ],
        actions: []
      )
    } else {
      template = CPInformationTemplate(
        title: title,
        layout: .leading,
        items: [CPInformationItem(title: "Bedug", detail: nil)],
        actions: []
      )
    }
    template.tabTitle = title
    template.tabImage = UIImage(systemName: "clock")
    return template
  }

  private func buildTodayTemplate(_ cache: PrayerScheduleCache?) -> CPTemplate {
    let label = cache?.todayLabel ?? "Today"
    let day = cache?.day() ?? []
    let rows: [CPListItem]
    if day.isEmpty {
      rows = [CPListItem(text: cache?.refresh ?? "Bedug", detailText: nil)]
    } else {
      rows = day.map { prayer in
        CPListItem(text: prayer.name, detailText: cache?.formatTime(prayer.date))
      }
    }
    let template = CPListTemplate(title: label, sections: [CPListSection(items: rows)])
    template.tabTitle = label
    template.tabImage = UIImage(systemName: "list.bullet")
    return template
  }

  private func buildRamadanTemplate(_ cache: PrayerScheduleCache) -> CPTemplate {
    let title = cache.ramadan?.title ?? cache.title
    let items: [CPInformationItem]
    if let phase = cache.ramadanPhase() {
      let countdownPrayer = CarPrayer(
        key: nil,
        name: phase.label,
        time: phase.target.timeIntervalSince1970 * 1000,
        end: nil
      )
      items = [
        CPInformationItem(title: phase.title, detail: phase.label),
        CPInformationItem(title: cache.countdownText(to: countdownPrayer), detail: phase.detail),
      ]
    } else {
      items = [
        CPInformationItem(title: cache.ramadanMessage() ?? cache.refresh, detail: nil),
      ]
    }
    let template = CPInformationTemplate(
      title: title,
      layout: .leading,
      items: items,
      actions: []
    )
    template.tabTitle = title
    template.tabImage = UIImage(systemName: "moon.stars")
    return template
  }
}
