/// Spacing steps on a 4-pt grid. Use these for padding and gaps instead of
/// raw numbers so screens share one rhythm.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii. Large, soft corners for cards and sheets on phone; desktop
/// uses the tighter [desktop] / [desktopLg] steps to sit nearer System
/// Settings. Controls are pill-shaped through the theme (`StadiumBorder`).
abstract final class AppRadii {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 28;

  /// Desktop chrome and cards (~System Settings grouped rows).
  static const double desktop = 10;

  /// Slightly larger desktop surfaces (hero foot, glass cards).
  static const double desktopLg = 12;
}

/// Shared dimensions for compact toolbar and navigation controls.
abstract final class AppControlSizes {
  static const double toolbarButton = 40;
  static const double toolbarIcon = 20;
  static const double navigationIcon = 24;
}

/// The brand typeface, bundled in `assets/fonts/plus_jakarta_sans/`.
const kBrandFont = 'PlusJakartaSans';
