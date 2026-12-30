import 'package:drawer_rail/drawer_rail.dart';
import 'package:flutter/gestures.dart';
// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('DrawerBadge', () {
    test('text badge exposes its label and is not a count', () {
      const badge = DrawerBadge.text('New');
      expect(badge.label, 'New');
      expect(badge.isCount, isFalse);
    });

    test('count badge hides when zero and clamps above 99', () {
      expect(const DrawerBadge.count(0).label, isNull);
      expect(const DrawerBadge.count(4).label, '4');
      expect(const DrawerBadge.count(150).label, '99+');
      expect(const DrawerBadge.count(4).isCount, isTrue);
    });

    test('badges compare by value', () {
      expect(const DrawerBadge.text('New'), const DrawerBadge.text('New'));
      expect(const DrawerBadge.count(4), const DrawerBadge.count(4));
      expect(
        const DrawerBadge.text('New'),
        isNot(const DrawerBadge.text('Beta')),
      );
      expect(const DrawerBadge.count(4), isNot(const DrawerBadge.text('4')));
      expect(
        const DrawerBadge.count(4).hashCode,
        const DrawerBadge.count(4).hashCode,
      );
    });
  });

  group('DrawerRailLabels', () {
    test('copyWith replaces only what it is given', () {
      const labels = DrawerRailLabels(searchHint: 'Buscar...');
      final translated = labels.copyWith(noResults: 'Nenhum resultado');

      expect(translated.searchHint, 'Buscar...');
      expect(translated.noResults, 'Nenhum resultado');
      expect(translated.expandTooltip, labels.expandTooltip);
      expect(
        labels.copyWith(clearSearchTooltip: 'Limpar').clearSearchTooltip,
        'Limpar',
      );
      expect(translated.clearSearchTooltip, 'Clear search');
    });

    test('labels compare by value', () {
      expect(
        const DrawerRailLabels(searchHint: 'a'),
        const DrawerRailLabels(searchHint: 'a'),
      );
      expect(
        const DrawerRailLabels(searchHint: 'a'),
        isNot(const DrawerRailLabels(searchHint: 'b')),
      );
      expect(
        const DrawerRailLabels(clearSearchTooltip: 'a'),
        isNot(const DrawerRailLabels(clearSearchTooltip: 'b')),
      );
    });

    test('fromMaterial takes the English Material strings', () {
      final labels =
          DrawerRailLabels.fromMaterial(const DefaultMaterialLocalizations());
      expect(labels.searchHint, 'Search');
      expect(labels.searchTooltip, 'Search');
      expect(labels.expandTooltip, 'Expand');
      expect(labels.collapseTooltip, 'Collapse');
      expect(labels.clearSearchTooltip, 'Clear text');
      expect(labels.noResults, 'No results found');
    });

    test('fromMaterial maps each Material string to its own label', () {
      final labels = DrawerRailLabels.fromMaterial(
        const _DistinctLocalizations(),
        noResults: 'none',
      );
      expect(labels.searchHint, 'search label');
      expect(labels.searchTooltip, 'search label');
      expect(labels.expandTooltip, 'collapsed hint');
      expect(labels.collapseTooltip, 'expanded hint');
      expect(labels.clearSearchTooltip, 'clear tooltip');
      expect(labels.noResults, 'none');
    });
  });

  group('DrawerRailController', () {
    test('notifies on collapse, selection and group toggles', () {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.toggleCollapsed();
      expect(controller.collapsed, isTrue);

      controller.select('a');
      expect(controller.selectedId, 'a');

      controller.toggleGroup('g');
      expect(controller.isGroupExpanded('g'), isTrue);

      expect(notifications, 3);
    });

    test('does not notify when setting the same value', () {
      final controller = DrawerRailController(collapsed: true);
      addTearDown(controller.dispose);

      var notifications = 0;
      controller.addListener(() => notifications++);
      controller.setCollapsed(true);

      expect(notifications, 0);
    });

    test('hover peek widens the rail without touching collapsed', () {
      final controller = DrawerRailController(collapsed: true);
      addTearDown(controller.dispose);

      controller.setHoverPeek(true);
      expect(controller.hoverPeeking, isTrue);
      expect(controller.railCollapsed, isFalse, reason: 'peeked open');
      expect(
        controller.collapsed,
        isTrue,
        reason: 'the persisted preference must survive a peek',
      );

      controller.setHoverPeek(false);
      expect(controller.railCollapsed, isTrue);
    });

    test('an explicit collapse drops a peek in flight', () {
      final controller = DrawerRailController(collapsed: true);
      addTearDown(controller.dispose);
      controller.setHoverPeek(true);

      controller.setCollapsed(true);

      expect(controller.hoverPeeking, isFalse);
      expect(controller.railCollapsed, isTrue);
    });

    test('hover hide narrows the panel without touching collapsed', () {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);

      controller.setHoverHidden(true);
      expect(controller.hoverHidden, isTrue);
      expect(controller.railCollapsed, isTrue, reason: 'hidden by hover');
      expect(
        controller.collapsed,
        isFalse,
        reason: 'the persisted preference must survive an auto-hide',
      );

      controller.setHoverHidden(false);
      expect(controller.railCollapsed, isFalse);
    });

    test('an explicit expand drops an auto-hide in flight', () {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);
      controller.setHoverHidden(true);

      controller.setCollapsed(false);

      expect(controller.hoverHidden, isFalse);
      expect(controller.railCollapsed, isFalse);
    });

    test('setGroupExpanded is idempotent', () {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setGroupExpanded('g', true);
      controller.setGroupExpanded('g', true);
      expect(controller.isGroupExpanded('g'), isTrue);
      expect(notifications, 1, reason: 'the second call changed nothing');

      controller.setGroupExpanded('g', false);
      expect(controller.isGroupExpanded('g'), isFalse);
      expect(notifications, 2);
    });

    test('an accordion keeps one group open, notifying once per open', () {
      final controller = DrawerRailController(
        accordion: true,
        initiallyExpanded: {'a'},
      );
      addTearDown(controller.dispose);

      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.toggleGroup('b');
      expect(controller.expandedGroups, {'b'});

      controller.setGroupExpanded('c', true);
      expect(controller.expandedGroups, {'c'});
      expect(notifications, 2);

      controller.toggleGroup('c');
      expect(
        controller.expandedGroups,
        isEmpty,
        reason: 'closing still closes',
      );
    });

    test('without accordion, groups open side by side', () {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);

      controller.toggleGroup('a');
      controller.setGroupExpanded('b', true);

      expect(controller.expandedGroups, {'a', 'b'});
    });
  });

  group('DrawerRailController.setHoverHold', () {
    test('holds and releases without touching the pinned state', () {
      final controller = DrawerRailController(collapsed: true);
      addTearDown(controller.dispose);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.setHoverHold(true);
      expect(controller.hoverHeld, isTrue);
      controller.setHoverHold(true);
      expect(notifications, 1, reason: 'same value, no notification');

      controller.setHoverHold(false);
      expect(controller.hoverHeld, isFalse);
      expect(controller.collapsed, isTrue);
      expect(notifications, 2);
    });
  });

  group('DrawerRailController.resetHoverState', () {
    test('clears both hover flags without touching the pinned state', () {
      final controller = DrawerRailController(collapsed: true);
      addTearDown(controller.dispose);
      controller.setHoverPeek(true);

      var notifications = 0;
      controller.addListener(() => notifications++);
      controller.resetHoverState();

      expect(controller.hoverPeeking, isFalse);
      expect(controller.collapsed, isTrue);
      expect(notifications, 1);

      controller.resetHoverState();
      expect(notifications, 1, reason: 'nothing left to clear');
    });

    test('also lets go of a hold, whose overlay went with the drawer', () {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);
      controller.setHoverHold(true);

      controller.resetHoverState();

      expect(controller.hoverHeld, isFalse);
    });

    test('is a no-op once the controller is disposed', () {
      final controller = DrawerRailController();
      controller.setHoverHidden(true);
      controller.dispose();

      // Teardown order is the caller's to choose, so this must not throw.
      expect(controller.resetHoverState, returnsNormally);
    });
  });

  group('DrawerRailTheme', () {
    test('copyWith replaces only what it is given', () {
      const base = DrawerRailTheme(expandedWidth: 400, railWidth: 60);
      final copy = base.copyWith(railWidth: 90);

      expect(copy.railWidth, 90);
      expect(copy.expandedWidth, 400, reason: 'untouched fields carry over');
    });

    test('hoverAdaptive turns on rail hover, but never groups or links', () {
      final theme = DrawerRailTheme.hoverAdaptive();

      expect(theme.railTrigger, DrawerActivationMode.hover);
      expect(
        theme.groupTrigger,
        DrawerActivationMode.click,
        reason: 'a group opening on the way to another item pushes that item '
            'out from under the pointer — every app on the preset undid it',
      );
      expect(theme.railAutoCollapse, isTrue);
      expect(
        theme.linkTrigger,
        DrawerActivationMode.click,
        reason: 'navigating on dwell is opt-in only — it is an a11y hazard',
      );
    });

    test('hoverAdaptive opens groups on hover when asked to', () {
      final theme = DrawerRailTheme.hoverAdaptive(
        groupTrigger: DrawerActivationMode.hover,
      );

      expect(theme.groupTrigger, DrawerActivationMode.hover);
      expect(theme.railTrigger, DrawerActivationMode.hover);
    });

    test('hoverAdaptive layers over a base theme', () {
      final theme = DrawerRailTheme.hoverAdaptive(
        base: const DrawerRailTheme(hoverEffect: DrawerHoverEffect.highlight),
        autoCollapse: false,
      );

      expect(theme.hoverEffect, DrawerHoverEffect.highlight);
      expect(theme.railTrigger, DrawerActivationMode.hover);
      expect(theme.railAutoCollapse, isFalse);
    });

    test('a custom badge color gets a readable foreground', () {
      const scheme = ColorScheme.light();
      final custom = const DrawerRailTheme(
        badgeTextColor: Color(0xFF312E81),
        badgeCountColor: Color(0xFFFDE68A),
      ).resolve(scheme);

      expect(
        custom.onBadgeTextColor,
        Colors.white,
        reason: 'onPrimaryContainer is a dark color, unreadable on dark indigo',
      );
      expect(custom.onBadgeCountColor, Colors.black);

      final defaults = const DrawerRailTheme().resolve(scheme);
      expect(defaults.onBadgeTextColor, scheme.onPrimaryContainer);
      expect(defaults.onBadgeCountColor, scheme.onError);
    });

    test('reduceMotion zeroes durations but keeps hover dwell delays', () {
      const theme = DrawerRailTheme();
      final resolved = theme.resolve(
        const ColorScheme.light(),
        reduceMotion: true,
      );

      expect(resolved.animationDuration, Duration.zero);
      expect(resolved.groupAnimationDuration, Duration.zero);
      expect(resolved.hoverAnimationDuration, Duration.zero);
      expect(
        resolved.hoverOpenDelay,
        const Duration(milliseconds: 120),
        reason: 'a dwell delay gates an interaction, not a motion effect',
      );
    });
  });

  group('AnimatedPressCard', () {
    testWidgets('an AnimatedPressCard without onTap is no focus stop',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              const AnimatedPressCard(child: Text('inert')),
              AnimatedPressCard(onTap: () {}, child: const Text('live')),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        Focus.of(tester.element(find.text('live'))).hasPrimaryFocus,
        isTrue,
      );

      // Alone, so its label cannot merge into the live card's node.
      await tester.pumpWidget(
        _wrap(const AnimatedPressCard(child: Text('inert'))),
      );
      expect(
        tester.getSemantics(find.text('inert')),
        // isSemantics replaces it from Flutter 3.40; 3.32, the floor, lacks it.
        // ignore: deprecated_member_use
        containsSemantics(isFocusable: false),
      );
      handle.dispose();
    });
  });

  group('DrawerRail widget', () {
    late DrawerRailController controller;

    setUp(() => controller = DrawerRailController());
    tearDown(() => controller.dispose());

    List<DrawerEntry> entries() => [
          const DrawerSection('Main'),
          DrawerLink(
            id: 'home',
            icon: Icons.home,
            label: 'Home',
            onTap: (_) {},
          ),
          DrawerLink(
            id: 'settings',
            icon: Icons.settings,
            label: 'Settings',
            onTap: (_) {},
          ),
        ];

    testWidgets('renders entries and selects on tap', (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(controller.selectedId, 'settings');
    });

    testWidgets('collapses to the rail and hides labels', (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );

      controller.setCollapsed(true);
      await tester.pumpAndSettle();

      // Labels are replaced by tooltips in the rail.
      expect(find.text('Home'), findsNothing);
      expect(find.byIcon(Icons.home), findsOneWidget);
    });

    testWidgets('search filters entries', (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );

      await tester.enterText(find.byType(TextField), 'sett');
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.byTooltip('Clear search'), findsOneWidget);
    });

    testWidgets('search ignores diacritics both ways', (tester) async {
      DrawerLink link(String id, String label) =>
          DrawerLink(id: id, icon: Icons.circle, label: label, onTap: (_) {});
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              link('acao', 'Ação'),
              link('plain', 'acao'),
              link('lodz', 'Łódź'),
            ],
          ),
        ),
      );
      Future<void> search(String query) async {
        await tester.enterText(find.byType(TextField), query);
        await tester.pumpAndSettle();
      }

      await search('acao');
      expect(find.text('Ação'), findsOneWidget);
      expect(find.text('Łódź'), findsNothing);

      await search('AÇÃO');
      expect(find.text('acao'), findsOneWidget, reason: 'lowercased first');

      await search('lodz');
      expect(find.text('Łódź'), findsOneWidget);
      expect(find.text('Ação'), findsNothing);
    });

    testWidgets('search ignores decomposed accents too', (tester) async {
      // "Ação" decomposed, as text from some file systems and APIs arrives:
      // "c" + U+0327 and "a" + U+0303.
      const decomposed = 'Ac\u0327a\u0303o';
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'acao',
                icon: Icons.circle,
                label: decomposed,
                onTap: (_) {},
              ),
            ],
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'acao');
      await tester.pumpAndSettle();
      expect(find.text(decomposed), findsOneWidget);
    });

    testWidgets('showSearch:false hides the search field and rail button',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            showSearch: false,
          ),
        ),
      );

      // No search field in the expanded panel.
      expect(find.byType(TextField), findsNothing);

      // No search button in the collapsed rail either.
      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.search_rounded), findsNothing);
    });

    // The unhovered card must never paint a shadow, whichever effect is set —
    // this guards against a shadow bleeding through as a colored haze.
    // AnimatedPressCard fades its lift, a surface with its shadow, in and out
    // as one AnimatedOpacity: the shadow paints while that is above 0.
    bool anyPressCardHasShadow(WidgetTester tester) {
      final lifts = tester
          .widgetList<AnimatedOpacity>(
            find.descendant(
              of: find.byType(AnimatedPressCard),
              matching: find.byType(AnimatedOpacity),
            ),
          )
          .where(
            (o) => switch (o.child) {
              DecoratedBox(decoration: BoxDecoration(:final boxShadow?)) =>
                boxShadow.isNotEmpty,
              _ => false,
            },
          );
      expect(
        lifts,
        isNotEmpty,
        reason: 'no lift under AnimatedPressCard — the check would be '
            'vacuously true',
      );
      return lifts.any((o) => o.opacity > 0);
    }

    Future<void> hoverHome(WidgetTester tester) async {
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(find.text('Home')));
      addTearDown(gesture.removePointer);
      await tester.pumpAndSettle();
    }

    testWidgets('hoverEffect.shadow lifts a hovered item, and only then',
        (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );
      await tester.pumpAndSettle();
      expect(anyPressCardHasShadow(tester), isFalse);

      await hoverHome(tester);
      expect(anyPressCardHasShadow(tester), isTrue);
    });

    testWidgets('hoverEffect.none never paints a hover shadow', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(hoverEffect: DrawerHoverEffect.none),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await hoverHome(tester);

      expect(anyPressCardHasShadow(tester), isFalse);
    });

    testWidgets('hoverEffect.highlight never paints a hover shadow',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              hoverEffect: DrawerHoverEffect.highlight,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await hoverHome(tester);

      expect(anyPressCardHasShadow(tester), isFalse);
    });

    testWidgets('applies custom theme icons and section casing',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              expandIcon: Icons.arrow_forward,
              sectionUppercase: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Custom expand icon is used in the collapsed rail header.
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right_rounded), findsNothing);
    });

    testWidgets('keeps original section casing when uppercase is off',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(sectionUppercase: false),
          ),
        ),
      );

      expect(find.text('Main'), findsOneWidget);
      expect(find.text('MAIN'), findsNothing);
    });

    // Finds the drawer's own outer container: the one whose border radius has
    // a single rounded side (the AnimatedPressCard containers round all sides).
    BorderRadius drawerEdgeRadius(WidgetTester tester) {
      for (final c in tester.widgetList<Container>(find.byType(Container))) {
        final deco = c.decoration;
        if (deco is BoxDecoration && deco.borderRadius is BorderRadius) {
          final br = deco.borderRadius! as BorderRadius;
          if (br.topLeft != br.topRight) return br;
        }
      }
      fail('drawer outer container not found');
    }

    testWidgets('rounds the right edge when positioned left', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(borderRadius: 24),
          ),
        ),
      );

      final br = drawerEdgeRadius(tester);
      expect(br.topRight, const Radius.circular(24));
      expect(br.bottomRight, const Radius.circular(24));
      expect(br.topLeft, Radius.zero);
      expect(br.bottomLeft, Radius.zero);
    });

    // ---- Hover activation (DrawerActivationMode) --------------------------

    List<DrawerEntry> groupedEntries() => [
          DrawerGroup(
            id: 'reports',
            icon: Icons.bar_chart,
            label: 'Reports',
            children: [
              DrawerLink(
                id: 'sales',
                icon: Icons.attach_money,
                label: 'Sales',
                onTap: (_) {},
              ),
            ],
          ),
        ];

    /// Two groups, for the cases where the pointer moves from one to the next.
    List<DrawerEntry> twoGroups() => [
          ...groupedEntries(),
          DrawerGroup(
            id: 'admin',
            icon: Icons.security,
            label: 'Admin',
            children: [
              DrawerLink(
                id: 'users',
                icon: Icons.person,
                label: 'Users',
                onTap: (_) {},
              ),
            ],
          ),
        ];

    double drawerWidth(WidgetTester tester) =>
        tester.getSize(find.byType(DrawerRail)).width;

    /// Parks a mouse pointer on [target]. Returns the gesture so the caller can
    /// move it away again.
    Future<TestGesture> hoverOver(WidgetTester tester, Finder target) async {
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(target));
      await tester.pump();
      return gesture;
    }

    testWidgets('railTrigger.hover peeks the rail open, then closes on exit',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              railTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(drawerWidth(tester), 76);

      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200)); // > openDelay 120
      await tester.pumpAndSettle();

      expect(drawerWidth(tester), 300);
      expect(
        controller.collapsed,
        isTrue,
        reason: 'a peek must not rewrite the pinned state',
      );

      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 300)); // > closeDelay 220
      await tester.pumpAndSettle();

      expect(drawerWidth(tester), 76);
    });

    testWidgets('railTrigger defaults to click and ignores hover',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );
      await tester.pumpAndSettle();

      await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(drawerWidth(tester), 76);
      expect(controller.hoverPeeking, isFalse);
    });

    testWidgets('groupTrigger.hover opens an inline group', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(controller.isGroupExpanded('reports'), isFalse);

      final gesture = await hoverOver(tester, find.text('Reports'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(controller.isGroupExpanded('reports'), isTrue);

      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(
        controller.isGroupExpanded('reports'),
        isFalse,
        reason: 'hover opened it, so leaving closes it',
      );
    });

    testWidgets('groupTrigger.hover opens the rail flyout', (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsNothing);

      final gesture = await hoverOver(tester, find.byIcon(Icons.bar_chart));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget, reason: 'flyout is open');

      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsNothing);
    });

    testWidgets('a group opened by clicking survives the pointer leaving',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(controller.isGroupExpanded('reports'), isTrue);

      final gesture = await hoverOver(tester, find.text('Reports'));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(controller.isGroupExpanded('reports'), isTrue);
    });

    testWidgets('linkTrigger.hover activates only after the dwell delay',
        (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home,
                label: 'Home',
                onTap: (_) => opened++,
              ),
            ],
            theme: const DrawerRailTheme(
              linkTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );

      // Passing through: nowhere near the 300ms dwell.
      final gesture = await hoverOver(tester, find.text('Home'));
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.selectedId, isNull);
      expect(opened, 0);

      // Resting on it: fires once, navigation included.
      await gesture.moveTo(tester.getCenter(find.text('Home')));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(controller.selectedId, 'home');
      expect(opened, 1);
    });

    testWidgets('linkTrigger defaults to click and ignores hover',
        (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );

      await hoverOver(tester, find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(controller.selectedId, isNull);
    });

    testWidgets('railAutoCollapse hides a drawer the user left expanded',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: DrawerRailTheme.hoverAdaptive(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(drawerWidth(tester), 300, reason: 'starts pinned open');

      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(drawerWidth(tester), 300, reason: 'entering keeps it open');

      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600)); // > 450ms
      await tester.pumpAndSettle();

      expect(drawerWidth(tester), 76, reason: 'leaving auto-collapses it');
      expect(
        controller.collapsed,
        isFalse,
        reason: 'an auto-hide must not rewrite the pinned state',
      );
      expect(controller.hoverHidden, isTrue);

      // Coming back reveals it again, symmetrically.
      await gesture.moveTo(tester.getCenter(find.byType(DrawerRail)));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(drawerWidth(tester), 300);
    });

    testWidgets('railAutoCollapse is off by default, so hover never closes it',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              railTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 800));
      await tester.pumpAndSettle();

      expect(drawerWidth(tester), 300);
      expect(controller.hoverHidden, isFalse);
    });

    testWidgets('a group hover opened closes again when the peek ends',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: DrawerRailTheme.hoverAdaptive(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Peek the rail open, then hover the group inside it.
      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      await gesture.moveTo(tester.getCenter(find.text('Reports')));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(controller.isGroupExpanded('reports'), isTrue);

      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(drawerWidth(tester), 76);
      expect(
        controller.isGroupExpanded('reports'),
        isFalse,
        reason: 'it must not still be open the next time the panel is shown',
      );
    });

    // ---- Cursors ----------------------------------------------------------

    testWidgets('clickable items get the click cursor, chrome gets basic',
        (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );
      await tester.pumpAndSettle();

      final inkWells = tester.widgetList<InkWell>(
        find.descendant(
          of: find.byType(AnimatedPressCard),
          matching: find.byType(InkWell),
        ),
      );
      expect(inkWells, isNotEmpty);
      for (final ink in inkWells) {
        expect(ink.mouseCursor, SystemMouseCursors.click);
      }

      // The drawer's own background states the arrow, so the pointer reverts
      // instead of carrying the hand cursor off an item.
      final region = tester.widget<MouseRegion>(
        find
            .descendant(
              of: find.byType(DrawerRail),
              matching: find.byType(MouseRegion),
            )
            .first,
      );
      expect(region.cursor, SystemMouseCursors.basic);
    });

    testWidgets('the cursor pair is themeable', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              clickableCursor: SystemMouseCursors.grab,
              inertCursor: SystemMouseCursors.forbidden,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final ink = tester
          .widgetList<InkWell>(
            find.descendant(
              of: find.byType(AnimatedPressCard),
              matching: find.byType(InkWell),
            ),
          )
          .first;
      expect(ink.mouseCursor, SystemMouseCursors.grab);
    });

    // ---- Motion -----------------------------------------------------------

    testWidgets('reduced motion zeroes animation durations', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: DrawerRail(controller: controller, entries: entries()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The collapse is instant rather than a 240ms slide, and lands straight
      // on the rail's own buttons.
      controller.setCollapsed(true);
      await tester.pump();
      expect(drawerWidth(tester), 76);
      expect(find.byTooltip('Home'), findsOneWidget);
    });

    // ---- Sweeping from one group to the next ------------------------------

    for (final accordion in [false, true]) {
      testWidgets(
          'sweeping from one inline group to the next moves nothing under '
          'the pointer (accordion: $accordion)', (tester) async {
        final c = DrawerRailController(accordion: accordion);
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRail(
              controller: c,
              entries: twoGroups(),
              theme: const DrawerRailTheme(
                groupTrigger: DrawerActivationMode.hover,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final gesture = await hoverOver(tester, find.text('Reports'));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        expect(c.isGroupExpanded('reports'), isTrue);

        // Closing Reports behind the pointer pulled Admin up from under it,
        // and the still pointer opened whatever slid there instead.
        final admin = tester.getCenter(find.text('Admin'));
        await gesture.moveTo(admin);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(c.expandedGroups, {'reports', 'admin'});
        expect(tester.getCenter(find.text('Admin')), admin);

        // Leaving the drawer closes what hover opened.
        await gesture.moveTo(const Offset(2000, 2000));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(c.expandedGroups, isEmpty);
      });
    }

    testWidgets(
        'a group hover opened, closed since by the accordion, opens on '
        'a click', (tester) async {
      final c = DrawerRailController(accordion: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: twoGroups(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await hoverOver(tester, find.text('Reports'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(c.isGroupExpanded('reports'), isTrue);

      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();
      expect(c.expandedGroups, {'admin'});

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(c.isGroupExpanded('reports'), isTrue);
    });

    testWidgets('an accordion closes the open group when another is clicked',
        (tester) async {
      final accordion = DrawerRailController(accordion: true);
      addTearDown(accordion.dispose);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: accordion, entries: twoGroups())),
      );

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Admin'));
      await tester.pumpAndSettle();

      expect(accordion.expandedGroups, {'admin'});
    });

    testWidgets('moving down the rail swaps the flyout instead of stacking one',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: twoGroups(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gesture = await hoverOver(tester, find.byIcon(Icons.bar_chart));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget);

      await gesture.moveTo(tester.getCenter(find.byIcon(Icons.security)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(find.text('Users'), findsOneWidget);
      expect(
        find.text('Sales'),
        findsNothing,
        reason: 'only one flyout at a time',
      );
    });

    testWidgets('a rail flyout opens clear of the buttons below it',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: twoGroups())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();

      final flyout = tester.getRect(
        find
            .ancestor(
              of: find.text('Sales'),
              matching: find.byType(MenuItemButton),
            )
            .first,
      );
      final railRight = tester.getRect(find.byType(DrawerRail)).right;

      expect(
        flyout.left,
        greaterThanOrEqualTo(railRight),
        reason: 'the flyout used to drop straight over the next rail button, '
            'putting the group underneath out of reach — and once beside it, '
            'still overlapped the rail by its content padding',
      );
    });

    testWidgets('a right-hand rail opens its flyout clear of it, to the left',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          Align(
            alignment: Alignment.centerRight,
            child: DrawerRail(
              controller: controller,
              entries: twoGroups(),
              theme: const DrawerRailTheme(position: DrawerRailPosition.right),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();

      final flyout = tester.getRect(
        find
            .ancestor(
              of: find.text('Sales'),
              matching: find.byType(MenuItemButton),
            )
            .first,
      );
      final railLeft = tester.getRect(find.byType(DrawerRail)).left;

      expect(flyout.right, lessThanOrEqualTo(railLeft));
    });

    testWidgets('a group with no children opens no empty flyout',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: const [
              DrawerGroup(
                id: 'empty',
                icon: Icons.folder,
                label: 'Empty',
                children: [],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.folder));
      await tester.pumpAndSettle();

      expect(find.byType(MenuItemButton), findsNothing);
    });

    testWidgets('a flyout hover open still pending as the rail peeks open',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: DrawerRailTheme.hoverAdaptive(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: const Offset(5, 5));
      addTearDown(gesture.removePointer);
      await tester.pump();
      // Onto the group button partway through the rail's own open delay, so
      // the peek replaces the rail before the flyout's timer runs.
      await tester.pump(const Duration(milliseconds: 60));
      await gesture.moveTo(tester.getCenter(find.byIcon(Icons.bar_chart)));
      await tester.pump(const Duration(milliseconds: 70));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'opening a flyout whose button had gone threw',
      );
      expect(controller.railCollapsed, isFalse);
    });

    testWidgets('a click closes a flyout reopened after the rail came back',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      final gesture = await hoverOver(tester, find.byIcon(Icons.bar_chart));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget, reason: 'hover opened it');

      // The app expands the drawer with the flyout up, tearing it down.
      controller.setCollapsed(false);
      await tester.pumpAndSettle();
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pumpAndSettle();
      controller.setCollapsed(true);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();
      expect(
        find.text('Sales'),
        findsNothing,
        reason: 'a stale hover-opened mark used to swallow this click',
      );
    });

    testWidgets('switching railTrigger off hover puts back the pinned state',
        (tester) async {
      Widget drawer(DrawerRailTheme theme) => _wrap(
            DrawerRail(
              controller: controller,
              entries: entries(),
              theme: theme,
            ),
          );
      await tester.pumpWidget(drawer(DrawerRailTheme.hoverAdaptive()));
      final gesture = await hoverOver(tester, find.text('Home'));
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(controller.hoverHidden, isTrue, reason: 'auto-hidden by hover');

      await tester.pumpWidget(drawer(const DrawerRailTheme()));
      await tester.pumpAndSettle();
      expect(
        controller.railCollapsed,
        isFalse,
        reason: 'nothing but hover ends an auto-hide, so it stuck for good',
      );
      expect(controller.collapsed, isFalse);
    });

    // ---- Layout -----------------------------------------------------------

    testWidgets('content stays anchored to the fixed edge while animating',
        (tester) async {
      for (final position in DrawerRailPosition.values) {
        final onRight = position == DrawerRailPosition.right;
        final local = DrawerRailController();
        addTearDown(local.dispose);

        await tester.pumpWidget(
          _wrap(
            Row(
              children: [
                if (onRight) const Expanded(child: SizedBox.expand()),
                DrawerRail(
                  controller: local,
                  entries: entries(),
                  theme: DrawerRailTheme(position: position),
                ),
                if (!onRight) const Expanded(child: SizedBox.expand()),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        local.setCollapsed(true);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));

        final drawer = tester.getRect(find.byType(DrawerRail));
        final icon = tester.getRect(find.byIcon(Icons.home));
        await tester.pumpAndSettle();

        final fixedEdgeGap =
            onRight ? drawer.right - icon.right : icon.left - drawer.left;
        final movingEdgeGap =
            onRight ? icon.left - drawer.left : drawer.right - icon.right;

        expect(
          fixedEdgeGap,
          lessThan(movingEdgeGap),
          reason: 'with $position the rail must be revealed against the edge '
              'that does not move; the content used to be laid out at the '
              'animating width and centred, so every item slid sideways',
        );
      }
    });

    // ---- Search -----------------------------------------------------------

    testWidgets('searching a group name offers all of its children',
        (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: groupedEntries())),
      );

      await tester.enterText(find.byType(TextField), 'repo');
      await tester.pumpAndSettle();

      expect(
        find.text('Sales'),
        findsOneWidget,
        reason: 'a group used to be searchable only through its children',
      );
    });

    testWidgets('pinning the drawer collapsed drops a running search',
        (tester) async {
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );

      await tester.enterText(find.byType(TextField), 'sett');
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);

      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      controller.setCollapsed(false);
      await tester.pumpAndSettle();

      expect(
        find.text('Home'),
        findsOneWidget,
        reason: 'a query left running behind the rail silently filtered the '
            'panel the next time it opened',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty,
      );
    });

    testWidgets('a hover peek does not throw away what was typed',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              railTrigger: DrawerActivationMode.hover,
              railAutoCollapse: true,
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'sett');
      // Done typing: a focused field holds the drawer open (see the test
      // below), and this one is about what happens once it does close.
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(controller.hoverHidden, isTrue, reason: 'auto-hidden to the rail');

      // Back in: the panel returns, and so should the query.
      await gesture.moveTo(tester.getCenter(find.byType(DrawerRail)));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'sett',
        reason: 'an auto-hide is transient and must not clear the field',
      );
      expect(find.text('Home'), findsNothing, reason: 'still filtered');
    });

    // ---- Press feedback ---------------------------------------------------

    /// The on-screen width of [finder], transforms included. [getSize] reports
    /// layout size and so is blind to a [Transform.scale].
    double renderedWidth(WidgetTester tester, Finder finder) =>
        tester.getRect(finder).width;

    testWidgets('a changed pressedScale takes effect on the next press',
        (tester) async {
      Widget build(double scale) => _wrap(
            Center(
              child: AnimatedPressCard(
                pressedScale: scale,
                onTap: () {},
                child: const Padding(
                  padding: EdgeInsets.zero,
                  child: SizedBox(width: 100, height: 40),
                ),
              ),
            ),
          );

      await tester.pumpWidget(build(0.97));
      await tester.pumpWidget(build(0.5));
      await tester.pump();

      final inner = find
          .descendant(
            of: find.byType(AnimatedPressCard),
            matching: find.byType(Padding),
          )
          .last;
      final restWidth = renderedWidth(tester, inner);

      final gesture =
          await tester.startGesture(tester.getCenter(find.byType(SizedBox)));
      // The first pump fires the tap-down deadline; the ticker advances after.
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 200));
      final pressedWidth = renderedWidth(tester, inner);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(
        pressedWidth / restWidth,
        closeTo(0.5, 0.02),
        reason: 'the tween used to be built once in initState, so a theme '
            'change went unnoticed for the life of the card',
      );
    });

    testWidgets('reduced motion stops items shrinking under the pointer',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: DrawerRail(controller: controller, entries: entries()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final card = find.byType(AnimatedPressCard).first;
      final inner =
          find.descendant(of: card, matching: find.byType(Container)).first;
      final restWidth = renderedWidth(tester, inner);

      final gesture = await tester.startGesture(tester.getCenter(card));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 200));
      final pressedWidth = renderedWidth(tester, inner);
      await gesture.up();
      await tester.pumpAndSettle();

      expect(
        pressedWidth,
        restWidth,
        reason: 'a scale is movement, so reduced motion switches it off '
            'outright rather than merely running it faster',
      );
    });

    // ---- Teardown ---------------------------------------------------------

    testWidgets('disposing mid-peek hands the controller back unpeeked',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              railTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(controller.hoverPeeking, isTrue);

      // Navigate away while the peek is live.
      await tester.pumpWidget(_wrap(const Text('somewhere else')));
      await tester.pumpAndSettle();

      expect(controller.hoverPeeking, isFalse);
      expect(
        controller.railCollapsed,
        isTrue,
        reason: 'a controller outliving the drawer used to report the wrong '
            'rail state for good',
      );
      await gesture.moveTo(const Offset(2000, 2000));
    });

    testWidgets('rounds the left edge when positioned right', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              borderRadius: 24,
              position: DrawerRailPosition.right,
            ),
          ),
        ),
      );

      final br = drawerEdgeRadius(tester);
      expect(br.topLeft, const Radius.circular(24));
      expect(br.bottomLeft, const Radius.circular(24));
      expect(br.topRight, Radius.zero);
      expect(br.bottomRight, Radius.zero);
    });

    // ---- 0.6.0: bugs the consuming apps ran into ----------------------------

    testWidgets('leaving the tree mid-peek does not break a listening shell',
        (tester) async {
      controller.setCollapsed(true);
      Widget app({required bool drawer}) => MaterialApp(
            home: Scaffold(
              body: _ListeningShell(
                controller: controller,
                drawer: drawer
                    ? DrawerRail(
                        controller: controller,
                        entries: entries(),
                        theme: const DrawerRailTheme(
                          railTrigger: DrawerActivationMode.hover,
                        ),
                      )
                    : null,
              ),
            ),
          );
      await tester.pumpWidget(app(drawer: true));
      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(controller.hoverPeeking, isTrue);

      await tester.pumpWidget(app(drawer: false));
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'the reset used to notify from dispose, with the tree locked, '
            'so a shell sizing its gutter off the controller threw',
      );
      expect(controller.hoverPeeking, isFalse);
      expect(find.text('rail: true'), findsOneWidget);
      await gesture.moveTo(const Offset(2000, 2000));
    });

    testWidgets('swapping the controller hands the old one back unpeeked',
        (tester) async {
      final other = DrawerRailController();
      addTearDown(other.dispose);
      controller.setCollapsed(true);
      const theme = DrawerRailTheme(railTrigger: DrawerActivationMode.hover);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(controller: controller, entries: entries(), theme: theme),
        ),
      );
      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(controller.hoverPeeking, isTrue);

      await tester.pumpWidget(
        _wrap(DrawerRail(controller: other, entries: entries(), theme: theme)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(controller.hoverPeeking, isFalse);
      await gesture.moveTo(const Offset(2000, 2000));
    });

    testWidgets('iconColor reaches link icons in the panel', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              iconColor: Color(0xFF00AA00),
              labelColor: Color(0xFFAA0000),
            ),
          ),
        ),
      );

      expect(
        tester.widget<Icon>(find.byIcon(Icons.home)).color,
        const Color(0xFF00AA00),
        reason: 'link icons used to take labelColor, so iconColor reached '
            'group headers and the rail but never a link in the panel',
      );
      expect(
        tester.widget<Text>(find.text('Home')).style?.color,
        const Color(0xFFAA0000),
      );
    });

    testWidgets('only the outer edge honours the safe-area inset',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(1200, 800),
              padding: EdgeInsets.only(right: 47),
            ),
            child: Scaffold(
              body: Row(
                children: [
                  DrawerRail(controller: controller, entries: entries()),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      );

      final rail = tester.getRect(find.byType(DrawerRail));
      expect(
        tester.getCenter(find.byIcon(Icons.home)).dx,
        moreOrLessEquals(rail.center.dx, epsilon: 1),
        reason: 'a notch on the far side used to pad the inner edge too, '
            'knocking the rail icons off centre',
      );
    });

    testWidgets('a focused search field holds a hover-opened panel open',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: DrawerRailTheme.hoverAdaptive(),
          ),
        ),
      );
      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'sett');

      // The pointer drifts off into the page while the user is still typing.
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(
        controller.railCollapsed,
        isFalse,
        reason: 'the panel used to close mid-word, taking the field with it',
      );

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isTrue, reason: 'the close runs after');
      expect(controller.collapsed, isTrue);
    });

    testWidgets('leaving the search field closes nothing hover did not put off',
        (tester) async {
      // A pinned-open drawer under autoCollapse, used from the keyboard: no
      // mouse pointer ever crosses it, so no close was ever put off, and the
      // field losing focus must not invent one.
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: DrawerRailTheme.hoverAdaptive(),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(controller.hoverHidden, isFalse);
    });

    testWidgets('setHoverHold keeps a peek open until it is released',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: DrawerRailTheme.hoverAdaptive(),
          ),
        ),
      );
      final gesture = await hoverOver(tester, find.byType(DrawerRail));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      // An app menu in the header opens; reaching for it leaves the drawer.
      controller.setHoverHold(true);
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(controller.hoverPeeking, isTrue, reason: 'held open');

      controller.setHoverHold(false);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(
        controller.hoverPeeking,
        isFalse,
        reason: 'the close that was put off runs once released',
      );
    });

    testWidgets('the header keeps its state across a collapse', (tester) async {
      var created = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            headerBuilder: (_, __) =>
                _CountingHeader(onCreate: () => created++),
          ),
        ),
      );
      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      controller.setCollapsed(false);
      await tester.pumpAndSettle();

      expect(
        created,
        1,
        reason: 'swapping a Row for a Column tore the header down, closing '
            'any menu open in it',
      );
    });

    testWidgets('reduced motion opens and closes a group without throwing',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: DrawerRail(
                controller: controller,
                entries: groupedEntries(),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Reports'));
      await tester.pump();
      expect(
        tester.takeException(),
        isNull,
        reason:
            'AnimatedCrossFade at a zero duration trips "RenderAnimatedSize '
            'was mutated in its own performLayout"',
      );
      expect(find.text('Sales').hitTestable(), findsOneWidget);

      await tester.tap(find.text('Reports'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Sales'), findsNothing);
    });

    testWidgets('clicking a group hover already opened pins it open',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      final gesture = await hoverOver(tester, find.text('Reports'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(controller.isGroupExpanded('reports'), isTrue);

      // A human click lands well after the 120ms hover open.
      await gesture.down(tester.getCenter(find.text('Reports')));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        controller.isGroupExpanded('reports'),
        isTrue,
        reason: 'the click used to toggle shut the group it was reaching for',
      );

      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(controller.isGroupExpanded('reports'), isTrue, reason: 'pinned');
    });

    testWidgets('clicking a rail flyout hover already opened keeps it open',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      final gesture = await hoverOver(tester, find.byIcon(Icons.bar_chart));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget);

      await gesture.down(tester.getCenter(find.byIcon(Icons.bar_chart)));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget);
    });

    testWidgets('a rail flyout opened by click survives the pointer leaving',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();

      final gesture = await hoverOver(tester, find.byIcon(Icons.bar_chart));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveTo(const Offset(2000, 2000));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(
        find.text('Sales'),
        findsOneWidget,
        reason: 'only what hover opened closes on exit, as inline groups do',
      );
    });

    testWidgets('the rail search button opens the panel without pinning it',
        (tester) async {
      String? opened;
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'settings',
                icon: Icons.settings,
                label: 'Settings',
                onTap: (_) => opened = 'settings',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isFalse);
      expect(
        controller.collapsed,
        isTrue,
        reason: 'searching from the rail used to save "expanded" as the '
            "user's preference",
      );
      expect(FocusManager.instance.primaryFocus, isNotNull);

      await tester.enterText(find.byType(TextField), 'sett');
      await tester.pump();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(opened, 'settings');
      expect(controller.railCollapsed, isTrue, reason: 'back to the rail');

      // A tap outside the drawer ends it too.
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isFalse);
      await tester.tapAt(const Offset(700, 300));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isTrue);
      expect(controller.collapsed, isTrue);
    });

    testWidgets('a tap in a held overlay does not end a rail-opened search',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isFalse);

      // A header menu holds the drawer; its overlay lies outside the drawer,
      // so a tap on one of its items lands as a tap outside.
      controller.setHoverHold(true);
      await tester.tapAt(const Offset(700, 300));
      await tester.pumpAndSettle();
      expect(
        controller.railCollapsed,
        isFalse,
        reason: 'the panel collapsed from under the open menu',
      );

      controller.setHoverHold(false);
      await tester.tapAt(const Offset(700, 300));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isTrue);
    });

    testWidgets('footerMaxHeight caps the footer, which then scrolls',
        (tester) async {
      Widget drawer({double? maxHeight}) => _wrap(
            DrawerRail(
              controller: controller,
              entries: entries(),
              theme: DrawerRailTheme(footerMaxHeight: maxHeight),
              footerBuilder: (_, __) => const SizedBox(
                key: Key('footer'),
                height: 200,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Text('Sign out'),
                ),
              ),
            ),
          );

      await tester.pumpWidget(drawer());
      expect(
        tester.getSize(find.byKey(const Key('footer'))).height,
        200,
        reason: 'without a cap the footer keeps its natural height',
      );

      await tester.pumpWidget(drawer(maxHeight: 80));
      final scroll = find
          .ancestor(
            of: find.byKey(const Key('footer')),
            matching: find.byType(SingleChildScrollView),
          )
          .first;
      expect(tester.getSize(scroll).height, 80);

      // What the cap hides is still reachable by scrolling.
      await tester.drag(scroll, const Offset(0, -200));
      await tester.pumpAndSettle();
      final viewport = tester.getRect(scroll);
      final signOut = tester.getCenter(find.text('Sign out'));
      expect(viewport.contains(signOut), isTrue);
    });

    group('in a short window', () {
      Widget drawer({
        double? cap,
        DrawerRailTheme? theme,
        bool withEntries = false,
      }) =>
          _wrap(
            Row(
              children: [
                DrawerRail(
                  controller: controller,
                  entries: entries(),
                  theme: theme ?? DrawerRailTheme(footerMaxHeight: cap),
                  headerBuilder: (_, __) => const Text('Logo'),
                  footerEntries: [
                    if (withEntries)
                      DrawerLink(
                        id: 'help',
                        label: 'Help',
                        icon: Icons.help,
                        onTap: (_) {},
                      ),
                  ],
                  footerBuilder: (_, __) => SizedBox(
                    height: 120,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () {},
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );

      void resize(WidgetTester tester, double height) {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(800, height);
        addTearDown(tester.view.reset);
      }

      final signOut = find.byIcon(Icons.logout).hitTestable();
      final help = find.byIcon(Icons.help).hitTestable();

      for (final cap in <double?>[null, 80]) {
        for (final collapsed in [false, true]) {
          for (final withEntries in [false, true]) {
            final shape = '${collapsed ? 'rail' : 'panel'}, cap $cap, '
                '${withEntries ? 'with' : 'without'} footer entries';

            testWidgets('nothing overflows: $shape', (tester) async {
              controller.setCollapsed(collapsed);
              // 60 is less than the header and the search need.
              for (final height in <double>[600, 300, 240, 200, 180, 60]) {
                resize(tester, height);
                await tester.pumpWidget(
                  drawer(cap: cap, withEntries: withEntries),
                );
                expect(tester.takeException(), isNull, reason: '$height');
              }
            });

            testWidgets('a drag reaches the whole foot: $shape',
                (tester) async {
              controller.setCollapsed(collapsed);
              for (final height in <double>[260, 240, 220, 200]) {
                resize(tester, height);
                await tester.pumpWidget(
                  drawer(cap: cap, withEntries: withEntries),
                );
                final logo = tester.getTopLeft(find.text('Logo'));

                // From the bottom edge down to the end, then back to the top
                // from the foot's first visible row.
                await tester.dragFrom(
                  Offset(20, height - 5),
                  const Offset(0, -400),
                );
                await tester.pumpAndSettle();
                expect(signOut, findsOneWidget, reason: '$height');
                if (withEntries) {
                  final foot = tester.getRect(
                    find
                        .ancestor(
                          of: find.byIcon(Icons.help),
                          matching: find.byType(SingleChildScrollView),
                        )
                        .first,
                  );
                  await tester.dragFrom(
                    foot.topLeft + const Offset(20, 5),
                    const Offset(0, 400),
                  );
                  await tester.pumpAndSettle();
                  expect(help, findsOneWidget, reason: '$height');
                }
                expect(tester.getTopLeft(find.text('Logo')), logo);
              }
            });
          }
        }
      }

      testWidgets('the wheel and Tab leave the header in place',
          (tester) async {
        resize(tester, 200);
        await tester.pumpWidget(drawer(withEntries: true));
        final logo = tester.getTopLeft(find.text('Logo'));

        for (var i = 0; i < 5; i++) {
          await tester.sendEventToBinding(
            const PointerScrollEvent(
              position: Offset(20, 190),
              scrollDelta: Offset(0, 100),
            ),
          );
          await tester.pump();
        }
        expect(signOut, findsOneWidget);
        expect(tester.getTopLeft(find.text('Logo')), logo);

        for (var i = 0; i < 12; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          expect(tester.getTopLeft(find.text('Logo')), logo);
        }
      });

      testWidgets("a ListTile's color stays inside the foot", (tester) async {
        resize(tester, 200);
        for (final cap in <double?>[null, 80]) {
          await tester.pumpWidget(
            _wrap(
              Row(
                children: [
                  DrawerRail(
                    controller: controller,
                    entries: entries(),
                    theme: DrawerRailTheme(footerMaxHeight: cap),
                    footerBuilder: (_, __) => const ListTile(
                      tileColor: Colors.red,
                      title: Text('Account'),
                    ),
                  ),
                ],
              ),
            ),
          );
          // The color is drawn on the nearest Material: outside the scroll
          // views, nothing would clip it.
          final canvas = find
              .ancestor(
                of: find.byType(ListTile),
                matching: find.byType(Material),
              )
              .first;
          expect(
            find.ancestor(
              of: canvas,
              matching: find.byType(SingleChildScrollView),
            ),
            findsNWidgets(cap == null ? 1 : 2),
          );
        }
      });

      const base = DrawerRailTheme(footerMaxHeight: 80);
      for (final MapEntry(key: name, value: theme) in {
        'v1': base,
        'v3': DrawerRailTheme.version(DrawerRailDesign.v3, base: base),
        'compact': DrawerRailTheme.compact(base: base),
      }.entries) {
        for (final collapsed in [false, true]) {
          testWidgets(
              'the cap holds while everything fits: '
              '$name ${collapsed ? 'rail' : 'panel'}', (tester) async {
            controller.setCollapsed(collapsed);
            Future<double> menuAt(double height) async {
              resize(tester, height);
              await tester.pumpWidget(
                drawer(theme: theme, withEntries: true),
              );
              await tester.pumpAndSettle();
              final capped = find
                  .ancestor(
                    of: find.byIcon(Icons.logout),
                    matching: find.byType(SingleChildScrollView),
                  )
                  .first;
              expect(tester.getRect(capped).height, 80);
              expect(tester.getRect(capped).bottom, height);
              return tester.getSize(find.byType(ListView)).height;
            }

            // The shortest window that fits all but the menu.
            expect(await menuAt(600 - await menuAt(600)), 0);
          });
        }
      }
    });

    testWidgets(
        'headerPadding, railHeaderPadding and searchPadding reach the '
        'chrome', (tester) async {
      const header = EdgeInsets.fromLTRB(1, 2, 3, 4);
      const railHeader = EdgeInsets.symmetric(vertical: 5);
      const search = EdgeInsets.fromLTRB(6, 7, 8, 9);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: entries(),
            theme: const DrawerRailTheme(
              headerPadding: header,
              railHeaderPadding: railHeader,
              searchPadding: search,
            ),
          ),
        ),
      );

      EdgeInsetsGeometry paddingAround(Finder child) => tester
          .widget<Padding>(
            find.ancestor(of: child, matching: find.byType(Padding)).first,
          )
          .padding;

      expect(paddingAround(find.byType(TextField)), search);
      expect(paddingAround(find.byType(Flex).first), header);

      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(paddingAround(find.byType(Flex).first), railHeader);
    });

    testWidgets('mutedColor, dividerColor and focusColor reach the chrome',
        (tester) async {
      const muted = Color(0xFF123456);
      const divider = Color(0xFF654321);
      const focus = Color(0xFFABCDEF);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: groupedEntries(),
            footerBuilder: (_, __) => const SizedBox(height: 10),
            theme: const DrawerRailTheme(
              mutedColor: muted,
              dividerColor: divider,
              focusColor: focus,
            ),
          ),
        ),
      );

      expect(
        tester
            .widget<Icon>(find.byIcon(Icons.keyboard_arrow_down_rounded))
            .color,
        muted,
      );
      expect(
        tester
            .widget<IconButton>(
              find.widgetWithIcon(IconButton, Icons.chevron_left_rounded),
            )
            .color,
        muted,
      );
      expect(tester.widget<Divider>(find.byType(Divider)).color, divider);
      final inkWell = tester.widget<InkWell>(
        find.ancestor(of: find.text('Reports'), matching: find.byType(InkWell)),
      );
      expect(inkWell.focusColor, focus);
    });

    testWidgets('keyboard focus on a rail button shows its tooltip',
        (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      controller.setCollapsed(true);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: controller, entries: entries())),
      );
      expect(find.text('Home'), findsNothing);

      Focus.of(tester.element(find.byIcon(Icons.home))).requestFocus();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        find.text('Home'),
        findsOneWidget,
        reason: 'the label is only a tooltip in the rail, and focus used to '
            'leave a keyboard user guessing what each icon does',
      );

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('labels stay out of an app-wide SelectionArea', (tester) async {
      await tester.pumpWidget(
        _wrap(
          SelectionArea(
            child: DrawerRail(controller: controller, entries: entries()),
          ),
        ),
      );

      expect(
        SelectionContainer.maybeOf(tester.element(find.text('Home'))),
        isNull,
        reason: 'a drag across the drawer used to leave a selection trail',
      );
    });

    testWidgets('flyout items show selection, danger and badges',
        (tester) async {
      controller
        ..setCollapsed(true)
        ..select('sales');
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            theme: const DrawerRailTheme(labelColor: Color(0xFF00AA00)),
            entries: [
              DrawerGroup(
                id: 'reports',
                icon: Icons.bar_chart,
                label: 'Reports',
                children: [
                  DrawerLink(
                    id: 'sales',
                    icon: Icons.attach_money,
                    label: 'Sales',
                    onTap: (_) {},
                  ),
                  DrawerLink(
                    id: 'stock',
                    icon: Icons.inventory,
                    label: 'Stock',
                    badge: const DrawerBadge.count(3),
                    onTap: (_) {},
                  ),
                  DrawerLink(
                    id: 'purge',
                    icon: Icons.delete,
                    label: 'Purge',
                    danger: true,
                    onTap: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();

      final scheme = Theme.of(tester.element(find.text('Sales'))).colorScheme;
      Color? colorOf(String label) =>
          tester.widget<Text>(find.text(label)).style?.color;
      expect(colorOf('Sales'), scheme.onPrimary, reason: 'selected pill');
      expect(colorOf('Stock'), const Color(0xFF00AA00), reason: 'labelColor');
      expect(colorOf('Purge'), scheme.error, reason: 'danger');
      expect(find.text('3'), findsOneWidget, reason: 'badge');
    });

    testWidgets('selectOnTap: false runs onTap and leaves selection alone',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            selectOnTap: false,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home,
                label: 'Home',
                onTap: (_) => taps++,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(controller.selectedId, isNull);
    });

    testWidgets('selectedIcon swaps in for the selected link and its group',
        (tester) async {
      controller.select('sales');
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                onTap: (_) {},
              ),
              DrawerGroup(
                id: 'reports',
                icon: Icons.folder_outlined,
                selectedIcon: Icons.folder,
                label: 'Reports',
                children: [
                  DrawerLink(
                    id: 'sales',
                    icon: Icons.attach_money,
                    label: 'Sales',
                    onTap: (_) {},
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.folder), findsOneWidget);

      controller.select('home');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byIcon(Icons.folder_outlined), findsOneWidget);

      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.home), findsOneWidget, reason: 'rail too');
    });
  });

  group('DrawerRailTheme as a ThemeExtension', () {
    /// Lays out a drawer inside an app whose [ThemeData] registers a
    /// [DrawerRailTheme] 320 wide (the default is 300), and returns its width.
    Future<double> widthIn(
      WidgetTester tester, {
      DrawerRailTheme? theme,
    }) async {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            extensions: const [DrawerRailTheme(expandedWidth: 320)],
          ),
          home: Scaffold(
            body: DrawerRail(
              controller: controller,
              entries: const [DrawerSection('Main')],
              theme: theme,
            ),
          ),
        ),
      );
      return tester.getSize(find.byType(DrawerRail)).width;
    }

    testWidgets('a drawer with no theme: picks up the extension',
        (tester) async {
      expect(await widthIn(tester), 320);
    });

    testWidgets('an explicit theme: wins over the extension', (tester) async {
      expect(
        await widthIn(tester, theme: const DrawerRailTheme(expandedWidth: 260)),
        260,
      );
    });

    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);
    const a = DrawerRailTheme(
      expandedWidth: 200,
      selectedColor: black,
      backgroundColor: black,
    );
    const b = DrawerRailTheme(
      expandedWidth: 400,
      selectedColor: white,
      hoverEffect: DrawerHoverEffect.highlight,
    );

    test('lerp blends a double', () {
      expect(a.lerp(b, 0).expandedWidth, 200);
      expect(a.lerp(b, 0.5).expandedWidth, 300);
      expect(a.lerp(b, 1).expandedWidth, 400);
    });

    test('lerp blends a color both themes set', () {
      expect(a.lerp(b, 0).selectedColor, black);
      expect(a.lerp(b, 0.5).selectedColor, Color.lerp(black, white, 0.5));
      expect(a.lerp(b, 1).selectedColor, white);
    });

    test('lerp switches, never blends, a color only one theme sets', () {
      // null means "derive from the ColorScheme"; blending towards it would
      // fade the color to transparent instead.
      expect(a.lerp(b, 0).backgroundColor, black);
      expect(a.lerp(b, 0.25).backgroundColor, black);
      expect(a.lerp(b, 0.5).backgroundColor, isNull);
      expect(a.lerp(b, 1).backgroundColor, isNull);
    });

    test('lerp switches an enum halfway', () {
      expect(a.lerp(b, 0).hoverEffect, DrawerHoverEffect.shadow);
      expect(a.lerp(b, 0.5).hoverEffect, DrawerHoverEffect.highlight);
      expect(a.lerp(b, 1).hoverEffect, DrawerHoverEffect.highlight);
    });
  });

  group('DrawerRail search keys and spaces', () {
    late DrawerRailController controller;
    late List<String> opened;

    setUp(() {
      controller = DrawerRailController();
      opened = [];
    });
    tearDown(() => controller.dispose());

    Widget drawer() => _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home,
                label: 'Home',
                onTap: (_) => opened.add('home'),
              ),
              DrawerLink(
                id: 'settings',
                icon: Icons.settings,
                label: 'Settings',
                onTap: (_) => opened.add('settings'),
              ),
            ],
          ),
        );

    testWidgets('a trailing space still finds the link', (tester) async {
      await tester.pumpWidget(drawer());

      await tester.enterText(find.byType(TextField), 'Settings ');
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.text('No results found'), findsNothing);
    });

    testWidgets('a query of only spaces hides nothing', (tester) async {
      await tester.pumpWidget(drawer());

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('No results found'), findsNothing);
      expect(
        find.byIcon(Icons.close_rounded),
        findsOneWidget,
        reason: 'the field is not empty, so it can still be cleared',
      );
    });

    testWidgets('Enter opens the top result', (tester) async {
      await tester.pumpWidget(drawer());

      await tester.enterText(find.byType(TextField), 'sett');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(opened, ['settings']);
      expect(controller.selectedId, 'settings');
    });

    testWidgets('Enter skips a disabled top result', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'setup',
                icon: Icons.lock,
                label: 'Setup',
                enabled: false,
                onTap: (_) => opened.add('setup'),
              ),
              DrawerLink(
                id: 'settings',
                icon: Icons.settings,
                label: 'Settings',
                onTap: (_) => opened.add('settings'),
              ),
            ],
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'set');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(opened, ['settings']);
    });

    testWidgets('Enter with no results opens nothing', (tester) async {
      await tester.pumpWidget(drawer());

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(opened, isEmpty);
      expect(controller.selectedId, isNull);
    });

    testWidgets('Enter with only spaces typed opens nothing', (tester) async {
      await tester.pumpWidget(drawer());

      await tester.enterText(find.byType(TextField), '  ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(opened, isEmpty, reason: 'every link matches, none was sought');
      expect(controller.selectedId, isNull);
    });

    testWidgets('Escape clears the query', (tester) async {
      await tester.pumpWidget(drawer());

      await tester.enterText(find.byType(TextField), 'sett');
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty,
      );
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('Escape clears, then ends a search the rail opened',
        (tester) async {
      controller.setCollapsed(true);
      await tester.pumpWidget(drawer());

      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isFalse);

      await tester.enterText(find.byType(TextField), 'sett');
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isFalse, reason: 'only cleared');

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(controller.railCollapsed, isTrue, reason: 'back to the rail');
      expect(controller.collapsed, isTrue);
      expect(opened, isEmpty);
    });

    testWidgets('turning showSearch off drops the filter with the field',
        (tester) async {
      Widget drawerWithSearch(bool showSearch) => _wrap(
            DrawerRail(
              controller: controller,
              showSearch: showSearch,
              entries: [
                DrawerLink(
                  id: 'home',
                  icon: Icons.home,
                  label: 'Home',
                  onTap: (_) {},
                ),
                DrawerLink(
                  id: 'settings',
                  icon: Icons.settings,
                  label: 'Settings',
                  onTap: (_) {},
                ),
              ],
            ),
          );
      await tester.pumpWidget(drawerWithSearch(true));
      await tester.enterText(find.byType(TextField), 'sett');
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);

      await tester.pumpWidget(drawerWithSearch(false));
      await tester.pumpAndSettle();
      expect(
        find.text('Home'),
        findsOneWidget,
        reason: 'the query used to keep filtering with no field to clear it',
      );
    });
  });
  group('DrawerRail duplicate ids', () {
    late DrawerRailController controller;

    setUp(() => controller = DrawerRailController());
    tearDown(() => controller.dispose());

    DrawerLink link(String id) =>
        DrawerLink(id: id, icon: Icons.home, label: id, onTap: (_) {});

    DrawerGroup folder(String id, List<DrawerLink> children) => DrawerGroup(
          id: id,
          icon: Icons.folder,
          label: id,
          children: children,
        );

    testWidgets('two links with one id throw', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(controller: controller, entries: [link('a'), link('a')]),
        ),
      );
      expect(tester.takeException(), isFlutterError);
    });

    testWidgets('a group child reusing a link id throws', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              link('a'),
              folder('g', [link('a')]),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isFlutterError);
    });

    testWidgets('unique ids do not throw', (tester) async {
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              link('a'),
              folder('g', [link('b')]),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('new entries with a duplicate throw on rebuild',
        (tester) async {
      Widget app(List<DrawerEntry> entries) =>
          _wrap(DrawerRail(controller: controller, entries: entries));
      await tester.pumpWidget(app([link('a'), link('b')]));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(app([link('a'), link('a')]));
      expect(tester.takeException(), isFlutterError);
    });
  });

  group('DrawerRail badge dots, RTL and disabled links', () {
    /// The badge dot of the rail button showing [icon].
    Finder railDot(IconData icon) => find.descendant(
          of: find
              .ancestor(of: find.byIcon(icon), matching: find.byType(Stack))
              .first,
          matching: find.byType(Container),
        );

    testWidgets('a text badge dot stays visible on the selected rail item',
        (tester) async {
      final controller =
          DrawerRailController(collapsed: true, selectedId: 'home');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home,
                label: 'Home',
                badge: const DrawerBadge.text('New'),
                onTap: (_) {},
              ),
              DrawerLink(
                id: 'settings',
                icon: Icons.settings,
                label: 'Settings',
                badge: const DrawerBadge.text('New'),
                onTap: (_) {},
              ),
            ],
          ),
        ),
      );

      final scheme =
          Theme.of(tester.element(find.byType(DrawerRail))).colorScheme;
      Color? dotColor(IconData icon) =>
          (tester.widget<Container>(railDot(icon)).decoration! as BoxDecoration)
              .color;
      expect(dotColor(Icons.home), scheme.onPrimary, reason: 'on the pill');
      expect(dotColor(Icons.settings), scheme.primary);
    });

    testWidgets('RTL indents group children and keeps the badge gap',
        (tester) async {
      final controller = DrawerRailController(initiallyExpanded: {'reports'});
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _wrap(
          Directionality(
            textDirection: TextDirection.rtl,
            child: DrawerRail(
              controller: controller,
              entries: [
                DrawerLink(
                  id: 'home',
                  icon: Icons.home,
                  label: 'Home',
                  badge: const DrawerBadge.count(2),
                  onTap: (_) {},
                ),
                DrawerGroup(
                  id: 'reports',
                  icon: Icons.bar_chart,
                  label: 'Reports',
                  children: [
                    DrawerLink(
                      id: 'sales',
                      icon: Icons.attach_money,
                      label: 'Sales',
                      badge: const DrawerBadge.text('New'),
                      onTap: (_) {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // In RTL the icons sit at the right, so the indent pushes leftwards.
      expect(
        tester.getRect(find.byIcon(Icons.home)).right -
            tester.getRect(find.byIcon(Icons.attach_money)).right,
        moreOrLessEquals(const DrawerRailTheme().groupChildIndent),
      );
      final pill = tester.getRect(
        find
            .ancestor(of: find.text('New'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect(
        tester.getRect(find.text('Sales')).left - pill.right,
        moreOrLessEquals(8),
      );

      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(railDot(Icons.home)).dx,
        lessThan(tester.getCenter(find.byIcon(Icons.home)).dx),
        reason: 'the rail dot sits at the top-start corner, mirrored',
      );
    });

    testWidgets('a disabled link does nothing in the panel or the rail',
        (tester) async {
      final handle = tester.ensureSemantics();
      final controller = DrawerRailController();
      addTearDown(controller.dispose);
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home,
                label: 'Home',
                onTap: (_) {},
              ),
              DrawerLink(
                id: 'settings',
                icon: Icons.settings,
                label: 'Settings',
                onTap: (_) {},
              ),
              DrawerLink(
                id: 'locked',
                icon: Icons.lock,
                label: 'Locked',
                enabled: false,
                onTap: (_) => taps++,
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Locked'));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(controller.selectedId, isNull);
      expect(
        tester.widget<Text>(find.text('Locked')).style?.color?.a,
        closeTo(0.38, 0.01),
        reason: 'muted',
      );
      expect(
        tester.getSemantics(find.text('Locked')),
        // ignore: deprecated_member_use
        containsSemantics(
          isFocusable: false,
          hasTapAction: false,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );

      controller.setCollapsed(true);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.lock));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(controller.selectedId, isNull);
      expect(
        tester.getSemantics(find.byIcon(Icons.lock)),
        // ignore: deprecated_member_use
        containsSemantics(
          isFocusable: false,
          hasTapAction: false,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('a disabled link does nothing in a rail flyout',
        (tester) async {
      final handle = tester.ensureSemantics();
      final controller = DrawerRailController(collapsed: true);
      addTearDown(controller.dispose);
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            entries: [
              DrawerGroup(
                id: 'reports',
                icon: Icons.bar_chart,
                label: 'Reports',
                children: [
                  DrawerLink(
                    id: 'sales',
                    icon: Icons.attach_money,
                    label: 'Sales',
                    onTap: (_) {},
                  ),
                  DrawerLink(
                    id: 'locked',
                    icon: Icons.lock,
                    label: 'Locked',
                    enabled: false,
                    onTap: (_) => taps++,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.text('Locked')),
        // ignore: deprecated_member_use
        containsSemantics(hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(find.text('Locked'));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(controller.selectedId, isNull);
      handle.dispose();
    });

    testWidgets('resting on a disabled link does nothing under hover',
        (tester) async {
      final controller = DrawerRailController();
      addTearDown(controller.dispose);
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: controller,
            theme: const DrawerRailTheme(
              linkTrigger: DrawerActivationMode.hover,
            ),
            entries: [
              DrawerLink(
                id: 'locked',
                icon: Icons.lock,
                label: 'Locked',
                enabled: false,
                onTap: (_) => taps++,
              ),
            ],
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('Locked')));
      await tester.pump(const Duration(milliseconds: 400)); // > dwell 300
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(controller.selectedId, isNull);
    });
  });

  group('DrawerRail semantics', () {
    late DrawerRailController controller;

    setUp(() => controller = DrawerRailController(selectedId: 'home'));
    tearDown(() => controller.dispose());

    Widget drawer() => _wrap(
          DrawerRail(
            controller: controller,
            showSearch: false,
            entries: [
              DrawerLink(
                id: 'home',
                icon: Icons.home,
                label: 'Home',
                onTap: (_) {},
              ),
              DrawerLink(
                id: 'settings',
                icon: Icons.settings,
                label: 'Settings',
                onTap: (_) {},
              ),
              DrawerGroup(
                id: 'reports',
                icon: Icons.bar_chart,
                label: 'Reports',
                children: [
                  DrawerLink(
                    id: 'sales',
                    icon: Icons.attach_money,
                    label: 'Sales',
                    onTap: (_) {},
                  ),
                ],
              ),
            ],
          ),
        );

    testWidgets('a panel link is a button that says whether it is current',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(drawer());

      expect(
        tester.getSemantics(find.text('Home')),
        // ignore: deprecated_member_use
        containsSemantics(isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.text('Settings')),
        // ignore: deprecated_member_use
        containsSemantics(isButton: true, isSelected: false),
      );
      handle.dispose();
    });

    testWidgets('a panel group says whether it is open', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(drawer());

      expect(
        tester.getSemantics(find.text('Reports')),
        // ignore: deprecated_member_use
        containsSemantics(
          isButton: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Reports')),
        // ignore: deprecated_member_use
        containsSemantics(hasExpandedState: true, isExpanded: true),
      );
      handle.dispose();
    });

    testWidgets('the rail exposes selection and an open flyout',
        (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(drawer());
      controller.setCollapsed(true);
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byIcon(Icons.home)),
        // ignore: deprecated_member_use
        containsSemantics(isButton: true, isSelected: true),
      );

      controller.select('sales');
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byIcon(Icons.bar_chart)),
        // ignore: deprecated_member_use
        containsSemantics(
          isButton: true,
          isSelected: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
        reason: 'a group holding the current page reads as selected',
      );

      await tester.tap(find.byIcon(Icons.bar_chart));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byIcon(Icons.bar_chart)),
        // ignore: deprecated_member_use
        containsSemantics(hasExpandedState: true, isExpanded: true),
      );
      expect(
        tester.getSemantics(find.text('Sales')),
        // ignore: deprecated_member_use
        containsSemantics(isSelected: true),
      );
      handle.dispose();
    });
  });
}

/// Material strings that all differ, so a swapped pair shows.
class _DistinctLocalizations extends DefaultMaterialLocalizations {
  const _DistinctLocalizations();

  @override
  String get searchFieldLabel => 'search label';

  @override
  String get collapsedIconTapHint => 'collapsed hint';

  @override
  String get expandedIconTapHint => 'expanded hint';

  @override
  String get clearButtonTooltip => 'clear tooltip';
}

/// A shell that rebuilds whenever the controller notifies, the way apps size
/// the gutter beside the drawer.
class _ListeningShell extends StatefulWidget {
  const _ListeningShell({required this.controller, this.drawer});

  final DrawerRailController controller;
  final Widget? drawer;

  @override
  State<_ListeningShell> createState() => _ListeningShellState();
}

class _ListeningShellState extends State<_ListeningShell> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (widget.drawer != null) widget.drawer!,
        Text('rail: ${widget.controller.railCollapsed}'),
      ],
    );
  }
}

/// A header that reports every time it is built from scratch.
class _CountingHeader extends StatefulWidget {
  const _CountingHeader({required this.onCreate});

  final VoidCallback onCreate;

  @override
  State<_CountingHeader> createState() => _CountingHeaderState();
}

class _CountingHeaderState extends State<_CountingHeader> {
  @override
  void initState() {
    super.initState();
    widget.onCreate();
  }

  @override
  Widget build(BuildContext context) => const Icon(Icons.person);
}
