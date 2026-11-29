import 'package:bedug/core/design/adaptive_scaffold.dart';
import 'package:bedug/core/design/desktop_sidebar.dart';
import 'package:bedug/core/design/liquid_glass.dart';
import 'package:bedug/core/theme/app_theme.dart';
import 'package:bedug/core/theme/app_theme_scope.dart';
import 'package:bedug/generated/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child) => MaterialApp(
  theme: buildAppTheme(Brightness.light),
  locale: const Locale('en'),
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    ...AppLocalizations.localizationsDelegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => AppThemeScope(child: child!),
  home: child,
);

const _destinations = [
  AdaptiveNavigationDestination(icon: Icons.schedule, label: 'Prayer times'),
  AdaptiveNavigationDestination(icon: Icons.mosque, label: 'Worship'),
  AdaptiveNavigationDestination(icon: Icons.settings, label: 'Settings'),
];

Future<void> _pumpShell(WidgetTester tester) async {
  await tester.pumpWidget(
    _app(
      AdaptiveScaffold(
        title: 'Bedug',
        showAppBar: false,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        destinations: _destinations,
        child: const SizedBox.expand(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('macOS shell uses a Settings-style sidebar, not a bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpShell(tester);

    expect(find.byType(DesktopSidebar), findsOneWidget);
    expect(find.text('Prayer times'), findsOneWidget);
    expect(find.byType(GlassNavBar), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(M3ENavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('Windows shell uses a sidebar, not a NavigationRail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpShell(tester);

    expect(find.byType(DesktopSidebar), findsOneWidget);
    expect(find.text('Worship'), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(M3ENavigationBar), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('Linux desktop shell uses a sidebar, not a bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpShell(tester);

    expect(find.byType(DesktopSidebar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(M3ENavigationBar), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('iPhone shell keeps the floating glass bottom bar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpShell(tester);

    expect(find.byType(GlassNavBar), findsOneWidget);
    expect(find.byType(DesktopSidebar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('desktop sidebar selects a tab by label', (tester) async {
    tester.view.physicalSize = const Size(1100, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var selected = 0;

    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => AdaptiveScaffold(
            title: 'Bedug',
            showAppBar: false,
            selectedIndex: selected,
            onDestinationSelected: (i) => setState(() => selected = i),
            destinations: _destinations,
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(selected, 2);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
