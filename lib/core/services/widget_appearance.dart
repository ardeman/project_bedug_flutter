import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/locale_provider.dart';

class WidgetAppearance {
  final bool showAnalog;
  final bool showSchedule;
  final bool showCurrent;
  final bool transparent;

  const WidgetAppearance({
    this.showAnalog = true,
    this.showSchedule = true,
    this.showCurrent = false,
    this.transparent = false,
  });
}

class WidgetAppearanceNotifier extends Notifier<WidgetAppearance> {
  @override
  WidgetAppearance build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return WidgetAppearance(
      showAnalog: prefs.getBool('widget_show_analog') ?? true,
      showSchedule: prefs.getBool('widget_show_schedule') ?? true,
      showCurrent: prefs.getBool('widget_show_current') ?? false,
      transparent: prefs.getBool('widget_transparent') ?? false,
    );
  }

  WidgetAppearance _copy({
    bool? showAnalog,
    bool? showSchedule,
    bool? showCurrent,
    bool? transparent,
  }) => WidgetAppearance(
    showAnalog: showAnalog ?? state.showAnalog,
    showSchedule: showSchedule ?? state.showSchedule,
    showCurrent: showCurrent ?? state.showCurrent,
    transparent: transparent ?? state.transparent,
  );

  Future<void> setShowAnalog(bool value) async {
    state = _copy(showAnalog: value);
    await ref
        .read(sharedPreferencesProvider)
        .setBool('widget_show_analog', value);
  }

  Future<void> setShowSchedule(bool value) async {
    state = _copy(showSchedule: value);
    await ref
        .read(sharedPreferencesProvider)
        .setBool('widget_show_schedule', value);
  }

  Future<void> setShowCurrent(bool value) async {
    state = _copy(showCurrent: value);
    await ref
        .read(sharedPreferencesProvider)
        .setBool('widget_show_current', value);
  }

  Future<void> setTransparent(bool value) async {
    state = _copy(transparent: value);
    await ref
        .read(sharedPreferencesProvider)
        .setBool('widget_transparent', value);
  }
}

final widgetAppearanceProvider =
    NotifierProvider<WidgetAppearanceNotifier, WidgetAppearance>(
      WidgetAppearanceNotifier.new,
    );
