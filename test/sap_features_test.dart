import 'package:drawer_rail/drawer_rail.dart';
import 'package:flutter/gestures.dart';
// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

DrawerLink _link(String id, {IconData? icon = Icons.circle_outlined}) =>
    DrawerLink(id: id, icon: icon, label: id, onTap: (_) {});

/// Three levels: Sales > Orders > Returns, beside a plain Home link.
List<DrawerEntry> _nested({void Function(BuildContext)? onSales}) => [
      _link('Home', icon: Icons.home),
      DrawerGroup(
        id: 'Sales',
        icon: Icons.sell,
        label: 'Sales',
        onTap: onSales,
        children: [
          _link('Leads', icon: null),
          DrawerGroup(
            id: 'Orders',
            label: 'Orders',
            children: [_link('Returns', icon: null)],
          ),
        ],
      ),
    ];

Future<TestGesture> _hover(WidgetTester tester, Finder target) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();
  await gesture.moveTo(tester.getCenter(target));
  await tester.pump();
  return gesture;
}

void main() {
  group('DrawerRailController modes', () {
    test('no mode until one is set, then it follows collapsed', () {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      expect(c.mode, isNull);

      c.setMode(DrawerRailMode.expandOnHover);
      expect(c.collapsed, isTrue);
      expect(c.mode, DrawerRailMode.expandOnHover);

      // Expanding by the toggle reports expanded; collapsing again goes back
      // to the rail mode the user chose.
      c.setCollapsed(false);
      expect(c.mode, DrawerRailMode.expanded);
      c.setCollapsed(true);
      expect(c.mode, DrawerRailMode.expandOnHover);

      c.setMode(DrawerRailMode.collapsed);
      expect(c.mode, DrawerRailMode.collapsed);
      c.setMode(DrawerRailMode.expanded);
      expect(c.collapsed, isFalse);
    });

    test('clearSelection notifies only when something was selected', () {
      final c = DrawerRailController(selectedId: 'Home');
      addTearDown(c.dispose);
      var calls = 0;
      c.addListener(() => calls++);
      c.clearSelection();
      expect(c.selectedId, isNull);
      c.clearSelection();
      expect(calls, 1);
    });

    test('a mode given to the constructor overrides collapsed', () {
      final c = DrawerRailController(mode: DrawerRailMode.collapsed);
      addTearDown(c.dispose);
      expect(c.collapsed, isTrue);
      expect(c.mode, DrawerRailMode.collapsed);
    });

    test('setMode drops a hover peek and notifies once', () {
      final c = DrawerRailController(collapsed: true)..setHoverPeek(true);
      addTearDown(c.dispose);
      var calls = 0;
      c.addListener(() => calls++);
      c.setMode(DrawerRailMode.collapsed);
      expect(c.hoverPeeking, isFalse);
      expect(calls, 1);
      c.setMode(DrawerRailMode.collapsed);
      expect(calls, 1, reason: 'no change, no notification');
    });

    test('expanded keeps the rail mode the theme gave, before any mode', () {
      final c = DrawerRailController()
        ..setMode(DrawerRailMode.expanded, expandOnHoverByDefault: true)
        ..setCollapsed(true);
      addTearDown(c.dispose);
      expect(c.mode, DrawerRailMode.expandOnHover);

      // Once a mode exists, it is the one kept.
      c
        ..setMode(DrawerRailMode.collapsed)
        ..setMode(DrawerRailMode.expanded, expandOnHoverByDefault: true)
        ..setCollapsed(true);
      expect(c.mode, DrawerRailMode.collapsed);
    });

    test('an accordion keeps the groups a nested group is in open', () {
      final c = DrawerRailController(accordion: true);
      addTearDown(c.dispose);
      c
        ..toggleGroup('a')
        ..toggleGroup('a1', ancestors: ['a']);
      expect(c.expandedGroups, {'a', 'a1'});
      c.toggleGroup('b');
      expect(c.expandedGroups, {'b'});
    });
  });

  group('DrawerRailLabels', () {
    test('the new strings copy and compare', () {
      const a = DrawerRailLabels();
      final b = a.copyWith(modeCollapsed: 'Recolhido', moreTooltip: 'Mais');
      expect(b.modeCollapsed, 'Recolhido');
      expect(b.moreTooltip, 'Mais');
      expect(b.modeExpanded, a.modeExpanded);
      expect(b, isNot(a));
      expect(a.copyWith(), a);
      expect(a.copyWith().hashCode, a.hashCode);
    });
  });

  group('DrawerRailTheme', () {
    test('compact shrinks the sizes and keeps the rest of its base', () {
      final t = DrawerRailTheme.compact(
        base: const DrawerRailTheme(expandedWidth: 260, wrapLabels: true),
      );
      expect(
        t.railItemHeight,
        lessThan(const DrawerRailTheme().railItemHeight),
      );
      expect(t.railWidth, lessThan(const DrawerRailTheme().railWidth));
      expect(t.expandedWidth, 260);
      expect(t.wrapLabels, isTrue);
      expect(t.labelTextStyle?.fontSize, 13);
    });

    test('compact never grows a smaller design', () {
      final t = DrawerRailTheme.compact(
        base: DrawerRailTheme.version(DrawerRailDesign.v3),
      );
      expect(t.railItemHeight, 32);
      expect(t.iconSize, 16);
      expect(t.railIconSize, 16);
      expect(t.itemBorderRadius, 6);
    });

    test('v3 in dark mode keeps its bar apart from the selected tint', () {
      final scheme = ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      );
      final t = DrawerRailTheme.version(
        DrawerRailDesign.v3,
        brightness: Brightness.dark,
      ).resolve(scheme);
      expect(t.selectedColor, scheme.secondaryContainer);
      expect(t.indicatorColor, isNot(t.selectedColor));
      expect(t.hoverHighlightColor, isNot(const Color(0x14223548)));
    });

    test('the new fields survive copyWith and switch halfway in lerp', () {
      const a = DrawerRailTheme();
      final b = a.copyWith(
        dynamicWidth: true,
        flyoutHeader: true,
        railOverflow: DrawerRailOverflow.menu,
        overflowIcon: Icons.more_vert,
        modeIcon: Icons.menu,
      );
      expect(b.dynamicWidth, isTrue);
      expect(b.railOverflow, DrawerRailOverflow.menu);
      expect(a.lerp(b, 0.4).flyoutHeader, isFalse);
      expect(a.lerp(b, 0.6).modeIcon, Icons.menu);
    });
  });

  group('fluid collapse', () {
    testWidgets('a bouncing collapse keeps the panel until it settles',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: [_link('Home', icon: Icons.home)],
            theme: const DrawerRailTheme(
              design: DrawerRailDesign.v2,
              animationDuration: Duration(milliseconds: 400),
              // Clamped, it touches 0 early and leaves it again.
              animationCurve: Curves.elasticOut,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      c.setCollapsed(true);
      await tester.pump();
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Home'), findsOneWidget, reason: 'frame $i');
      }
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('an overshooting group curve opens a v2 flyout',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(),
            theme: const DrawerRailTheme(
              design: DrawerRailDesign.v2,
              groupAnimationCurve: Curves.easeOutBack,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.sell));
      // Past 1 halfway through.
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Leads'), findsOneWidget);
    });

    testWidgets('the panel turns into the rail without a jump', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      final entries = [
        const DrawerSection('Main'),
        _link('Home', icon: Icons.home),
        const DrawerSection('More'),
        _link('Settings', icon: Icons.settings),
      ];
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: entries,
            showSearch: false,
            theme: const DrawerRailTheme(design: DrawerRailDesign.v2),
          ),
        ),
      );
      await tester.pumpAndSettle();

      c.setCollapsed(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Mid-way the panel is still there, its labels fading.
      expect(find.text('Settings'), findsOneWidget);

      // One frame before the end, still the panel...
      await tester.pump(const Duration(milliseconds: 139));
      expect(find.byTooltip('Settings'), findsNothing);
      final before = tester.getRect(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      // ...and then the rail, its icon exactly where the panel left it.
      expect(find.byTooltip('Settings'), findsOneWidget);
      final after = tester.getRect(find.byIcon(Icons.settings));
      expect((before.center - after.center).distance, lessThan(1));
      expect((before.width - after.width).abs(), lessThan(0.5));
    });

    testWidgets('a long label is clipped, never ellipsized, mid-animation',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            theme: const DrawerRailTheme(design: DrawerRailDesign.v2),
            entries: [_link('A label long enough to need the room')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final settled = tester.getSize(find.byType(Text).last).width;

      c.setCollapsed(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.getSize(find.byType(Text).last).width, settled);
    });
  });

  group('design', () {
    testWidgets('v1 swaps straight to the rail, as it always has',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: c, entries: [_link('Home')])),
      );
      c.setCollapsed(true);
      await tester.pump();
      expect(find.byTooltip('Home'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('v1 builds its content once per change, not on every frame',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      var builds = 0;
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              DrawerRail(
                controller: c,
                entries: [_link('Home')],
                headerBuilder: (context, collapsed) {
                  builds++;
                  return const SizedBox(height: 8);
                },
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      builds = 0;
      c.setCollapsed(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final mid = tester.getSize(find.byType(DrawerRail)).width;
      await tester.pumpAndSettle();
      expect(mid, inExclusiveRange(76, 300), reason: 'the width still slides');
      expect(builds, 1);
    });

    testWidgets('v2 on the right glides its icons in with the moving edge',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              const Expanded(child: SizedBox.expand()),
              DrawerRail(
                controller: c,
                entries: [_link('Home', icon: Icons.home)],
                theme: const DrawerRailTheme(
                  design: DrawerRailDesign.v2,
                  position: DrawerRailPosition.right,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      c.setCollapsed(true);
      for (var ms = 0; ms < 240; ms += 40) {
        await tester.pump(const Duration(milliseconds: 40));
        final drawer = tester.getRect(find.byType(DrawerRail));
        final icon = tester.getRect(find.byIcon(Icons.home));
        expect(
          icon.left >= drawer.left - 0.5 && icon.right <= drawer.right + 0.5,
          isTrue,
          reason: 'the icon left the visible drawer at ${ms}ms',
        );
      }
      await tester.pumpAndSettle();
    });

    testWidgets('v2 eases a rail flyout in instead of popping it up',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(),
            theme: const DrawerRailTheme(design: DrawerRailDesign.v2),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.sell));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      final surface = find.ancestor(
        of: find.text('Leads'),
        matching: find.byType(Opacity),
      );
      double fade() => tester.widget<Opacity>(surface.first).opacity;
      expect(fade(), lessThan(1), reason: 'still fading in');
      await tester.pumpAndSettle();
      expect(fade(), 1);
      await tester.tap(find.text('Leads'));
      await tester.pumpAndSettle();
      expect(c.selectedId, 'Leads');
    });

    testWidgets('v2 pops a new badge count in', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      Widget drawer(int count) => _wrap(
            DrawerRail(
              controller: c,
              entries: [
                DrawerLink(
                  id: 'Inbox',
                  icon: Icons.inbox,
                  label: 'Inbox',
                  badge: DrawerBadge.count(count),
                  onTap: (_) {},
                ),
              ],
              theme: const DrawerRailTheme(design: DrawerRailDesign.v2),
            ),
          );
      await tester.pumpWidget(drawer(3));
      await tester.pumpAndSettle();
      await tester.pumpWidget(drawer(4));
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('3'), findsOneWidget, reason: 'the old count leaves');
      expect(find.text('4'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('3'), findsNothing);
      expect(find.text('4'), findsOneWidget);
    });
  });

  group('v3 (Horizon)', () {
    final v3 = DrawerRailTheme.version(DrawerRailDesign.v3);

    test('version sets the measured Horizon values and keeps the base', () {
      final t = DrawerRailTheme.version(
        DrawerRailDesign.v3,
        base: const DrawerRailTheme(wrapLabels: true),
      );
      expect(t.design, DrawerRailDesign.v3);
      expect(t.expandedWidth, 256);
      expect(t.railWidth, 64);
      expect(t.railItemHeight, 32);
      expect(t.selectedColor, const Color(0xFFEBF8FF));
      expect(t.indicatorColor, const Color(0xFF0064D9));
      expect(t.wrapLabels, isTrue);
      final dark = DrawerRailTheme.version(
        DrawerRailDesign.v3,
        brightness: Brightness.dark,
      );
      expect(
        dark.selectedColor,
        isNull,
        reason: 'dark mode leaves the colors to the ColorScheme',
      );
      expect(DrawerRailTheme.version(DrawerRailDesign.v2).expandedWidth, 300);
    });

    Finder bar() => find.byWidgetPredicate(
          (w) =>
              w is Container &&
              w.constraints?.maxWidth == 3 &&
              w.color == const Color(0xFF0064D9),
        );

    testWidgets('the selected item gets the bar, in the panel and the rail',
        (tester) async {
      final c = DrawerRailController(selectedId: 'Home');
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: c, theme: v3, entries: _nested())),
      );
      await tester.pumpAndSettle();
      expect(bar(), findsOneWidget);
      c.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(bar(), findsOneWidget);
    });

    testWidgets('a group in the rail gets the arrow beside its icon',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(DrawerRail(controller: c, theme: v3, entries: _nested())),
      );
      await tester.pumpAndSettle();
      final arrow = find.byWidgetPredicate(
        (w) =>
            w is Icon && w.icon == Icons.chevron_right_rounded && w.size == 12,
      );
      expect(arrow, findsOneWidget);
      expect(
        tester.getCenter(arrow).dx,
        greaterThan(tester.getCenter(find.byIcon(Icons.sell)).dx),
      );
    });

    testWidgets('an emphasized link takes the accent', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            theme: v3,
            entries: const [],
            footerEntries: [
              DrawerLink(
                id: 'create',
                icon: Icons.add,
                label: 'Quick Create',
                emphasized: true,
                onTap: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Icon>(find.byIcon(Icons.add)).color,
        const Color(0xFF0064D9),
      );
    });

    testWidgets('collapses without a jump, like v2', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            theme: v3,
            showSearch: false,
            entries: [
              const DrawerSection('Main'),
              _link('Home', icon: Icons.home),
              _link('Settings', icon: Icons.settings),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      c.setCollapsed(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 299));
      final before = tester.getRect(find.byIcon(Icons.settings));
      await tester.pumpAndSettle();
      final after = tester.getRect(find.byIcon(Icons.settings));
      expect((before.center - after.center).distance, lessThan(1));
    });
  });

  group('collapseButton', () {
    Future<DrawerRailController> pump(
      WidgetTester tester,
      DrawerCollapseButton style,
    ) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: [_link('Home', icon: Icons.home)],
            collapseButton: style,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('none hides it', (tester) async {
      await pump(tester, DrawerCollapseButton.none);
      expect(find.byTooltip('Collapse'), findsNothing);
      expect(find.byTooltip('Sidebar'), findsNothing);
    });

    testWidgets('menu opens the modes and applies the one picked',
        (tester) async {
      final c = await pump(tester, DrawerCollapseButton.menu);
      expect(find.byTooltip('Collapse'), findsNothing);

      await tester.tap(find.byTooltip('Sidebar'));
      await tester.pumpAndSettle();
      expect(find.text('Expanded'), findsOneWidget);
      expect(find.text('Expand on hover'), findsOneWidget);

      await tester.tap(find.text('Collapsed'));
      await tester.pumpAndSettle();
      expect(c.mode, DrawerRailMode.collapsed);
      expect(c.railCollapsed, isTrue);
      expect(c.hoverHeld, isFalse, reason: 'the menu let go of the drawer');
    });

    testWidgets(
        'toggleWithContextMenu: a tap toggles, a long press offers '
        'the modes', (tester) async {
      final c = await pump(tester, DrawerCollapseButton.toggleWithContextMenu);
      await tester.longPress(find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      expect(find.text('Expand on hover'), findsOneWidget);
      await tester.tap(find.text('Expand on hover'));
      await tester.pumpAndSettle();
      expect(c.mode, DrawerRailMode.expandOnHover);

      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      expect(c.collapsed, isFalse);
    });

    testWidgets(
        "picking Expanded keeps the theme's hover for the next collapse",
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: [_link('Home', icon: Icons.home)],
            collapseButton: DrawerCollapseButton.menu,
            theme: const DrawerRailTheme(
              railTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sidebar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expanded'));
      await tester.pumpAndSettle();
      c.setCollapsed(true);
      expect(c.mode, DrawerRailMode.expandOnHover);
    });

    testWidgets('toggleWithArrow: the arrow opens the modes', (tester) async {
      await pump(tester, DrawerCollapseButton.toggleWithArrow);
      expect(find.byTooltip('Collapse'), findsOneWidget);
      // It shows under the pointer.
      await _hover(tester, find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sidebar'));
      await tester.pumpAndSettle();
      expect(find.text('Collapsed'), findsOneWidget);
    });

    testWidgets('toggleWithArrow: the hidden arrow takes no taps',
        (tester) async {
      final c = await pump(tester, DrawerCollapseButton.toggleWithArrow);
      // A touch screen never hovers: the toggle's corner must still toggle.
      await tester.tapAt(tester.getCenter(find.byTooltip('Sidebar')));
      await tester.pumpAndSettle();
      expect(find.text('Collapsed'), findsNothing);
      expect(c.collapsed, isTrue);
    });

    testWidgets('toggleWithArrow: a hovered chevron still toggles',
        (tester) async {
      final c = await pump(tester, DrawerCollapseButton.toggleWithArrow);
      await _hover(tester, find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      expect(find.text('Collapsed'), findsNothing);
      expect(c.collapsed, isTrue);
    });

    testWidgets('toggleWithContextMenu: a right-click offers the modes',
        (tester) async {
      await pump(tester, DrawerCollapseButton.toggleWithContextMenu);
      await tester.tap(
        find.byTooltip('Collapse'),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('Expand on hover'), findsOneWidget);
    });

    testWidgets('turning "close on exit" off shows the panel it hid',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      Widget app(bool autoCollapse) => _wrap(
            Row(
              children: [
                DrawerRail(
                  controller: c,
                  entries: [_link('Home', icon: Icons.home)],
                  theme: DrawerRailTheme.hoverAdaptive(
                    autoCollapse: autoCollapse,
                  ),
                ),
                const Expanded(child: SizedBox.expand()),
              ],
            ),
          );
      await tester.pumpWidget(app(true));
      await tester.pumpAndSettle();
      final gesture = await _hover(tester, find.byIcon(Icons.home));
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.moveTo(const Offset(700, 300));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(c.hoverHidden, isTrue);

      await tester.pumpWidget(app(false));
      await tester.pumpAndSettle();
      expect(c.hoverHidden, isFalse);
      expect(c.railCollapsed, isFalse);
    });

    testWidgets('expandOnHover peeks the rail open whatever the theme says',
        (tester) async {
      final c = DrawerRailController(mode: DrawerRailMode.expandOnHover);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              DrawerRail(
                controller: c,
                entries: [_link('Home', icon: Icons.home)],
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _hover(tester, find.byIcon(Icons.home));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(c.hoverPeeking, isTrue);
      expect(c.collapsed, isTrue, reason: 'a peek never pins');
    });
  });

  group('hover rail', () {
    testWidgets('a rail tooltip waits for the peek instead of flashing',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              DrawerRail(
                controller: c,
                theme: DrawerRailTheme.hoverAdaptive(),
                entries: [_link('Home', icon: Icons.home)],
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _hover(tester, find.byIcon(Icons.home));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('Home'), findsNothing);
      await tester.pumpAndSettle();
      expect(c.hoverPeeking, isTrue);
    });

    testWidgets('a hovered row eases into the surface without going grey',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            theme: const DrawerRailTheme(
              backgroundColor: Colors.white,
              hoverAnimationDuration: Duration(milliseconds: 200),
            ),
            entries: [_link('Home', icon: Icons.home), _link('Other')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _hover(tester, find.text('Home'));
      await tester.pump(const Duration(milliseconds: 100));
      final shadowed = tester
          .widgetList<DecoratedBox>(
            find.descendant(
              of: find.ancestor(
                of: find.text('Home'),
                matching: find.byType(AnimatedPressCard),
              ),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((d) => d.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.boxShadow?.isNotEmpty ?? false);
      // Mid-way, a shadow under a see-through fill shows through it as grey.
      expect(shadowed, isNotEmpty);
      expect(shadowed.map((d) => d.color!.a), everyElement(1.0));
    });

    testWidgets('a quick click on a rail group keeps its flyout',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              DrawerRail(
                controller: c,
                theme: DrawerRailTheme.hoverAdaptive(),
                entries: _nested(),
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _hover(tester, find.byIcon(Icons.sell));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byIcon(Icons.sell));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Leads'), findsOneWidget);
      expect(c.hoverPeeking, isFalse);
    });
  });

  group('nested groups', () {
    testWidgets('open level by level, and the accordion keeps parents open',
        (tester) async {
      final c = DrawerRailController(accordion: true);
      addTearDown(c.dispose);
      await tester
          .pumpWidget(_wrap(DrawerRail(controller: c, entries: _nested())));

      // A closed group keeps its children mounted, faded out and inert.
      expect(find.text('Leads').hitTestable(), findsNothing);
      await tester.tap(find.text('Sales'));
      await tester.pumpAndSettle();
      expect(find.text('Leads'), findsOneWidget);
      expect(find.text('Returns').hitTestable(), findsNothing);

      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Returns'), findsOneWidget);
      expect(c.expandedGroups, {'Sales', 'Orders'});
    });

    testWidgets('the third level is indented past the second', (tester) async {
      final c = DrawerRailController(initiallyExpanded: {'Sales', 'Orders'});
      addTearDown(c.dispose);
      await tester
          .pumpWidget(_wrap(DrawerRail(controller: c, entries: _nested())));
      await tester.pumpAndSettle();
      final level2 = tester.getTopLeft(find.text('Leads')).dx;
      final level3 = tester.getTopLeft(find.text('Returns')).dx;
      expect(level3, greaterThan(level2));
    });

    testWidgets('search reaches the third level', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester
          .pumpWidget(_wrap(DrawerRail(controller: c, entries: _nested())));
      await tester.enterText(find.byType(TextField), 'retu');
      await tester.pumpAndSettle();
      expect(find.text('Returns'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    });

    testWidgets('a nested group opens as a submenu of the rail flyout',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester
          .pumpWidget(_wrap(DrawerRail(controller: c, entries: _nested())));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.sell));
      await tester.pumpAndSettle();
      expect(find.byType(SubmenuButton), findsOneWidget);
      await tester.tap(find.text('Orders'));
      await tester.pumpAndSettle();
      expect(find.text('Returns'), findsOneWidget);
    });

    testWidgets('a hover-opened flyout stays open in its submenu',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(),
            theme: const DrawerRailTheme(
              groupTrigger: DrawerActivationMode.hover,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final gesture = await _hover(tester, find.byIcon(Icons.sell));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      await gesture.moveTo(tester.getCenter(find.text('Orders')));
      await tester.pumpAndSettle();
      expect(find.text('Returns'), findsOneWidget);

      await gesture.moveTo(tester.getCenter(find.text('Returns')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(find.text('Returns'), findsOneWidget);
    });

    testWidgets('a duplicate id deep inside a group is caught', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: [
              _link('Returns'),
              ..._nested(),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isA<FlutterError>());
    });
  });

  group('a group that navigates', () {
    testWidgets('its label navigates and selects; its chevron only toggles',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      var opened = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(onSales: (_) => opened++),
          ),
        ),
      );

      await tester.tap(find.text('Sales'));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(c.selectedId, 'Sales');
      expect(c.isGroupExpanded('Sales'), isFalse);

      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(c.isGroupExpanded('Sales'), isTrue);
    });

    testWidgets('its rail flyout gets a header that navigates', (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      var opened = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(onSales: (_) => opened++),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.sell));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sales'));
      await tester.pumpAndSettle();
      expect(opened, 1);
    });

    testWidgets('with no children, its rail button still reaches it',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      var opened = 0;
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: [
              DrawerGroup(
                id: 'Hub',
                icon: Icons.hub,
                label: 'Hub',
                onTap: (_) => opened++,
                children: const [],
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.hub));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hub'));
      await tester.pumpAndSettle();
      expect(opened, 1);
    });

    testWidgets('an open flyout hides its button\'s tooltip', (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(),
            theme: const DrawerRailTheme(flyoutHeader: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final gesture = await _hover(tester, find.byIcon(Icons.sell));
      await tester.pump(const Duration(seconds: 1));
      // The tooltip is up under the pointer...
      expect(find.text('Sales'), findsOneWidget);
      await gesture.down(tester.getCenter(find.byIcon(Icons.sell)));
      await gesture.up();
      await tester.pumpAndSettle();
      // The pointer resting on the button again used to bring it back.
      await gesture.moveBy(const Offset(2, 0));
      await tester.pump(const Duration(seconds: 1));
      // ...and once the flyout opens, only its title says "Sales".
      expect(find.text('Sales'), findsOneWidget);
      expect(find.text('Leads'), findsOneWidget);
    });

    testWidgets('flyoutHeader titles a plain group\'s flyout', (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: _nested(),
            theme: const DrawerRailTheme(flyoutHeader: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.sell));
      await tester.pumpAndSettle();
      expect(find.text('Sales'), findsOneWidget);
    });
  });

  group('layout options', () {
    testWidgets('footerEntries sit below the menu in both shapes',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: [_link('Home', icon: Icons.home)],
            footerEntries: [_link('Settings', icon: Icons.settings)],
          ),
        ),
      );
      expect(
        tester.getTopLeft(find.text('Settings')).dy,
        greaterThan(tester.getTopLeft(find.text('Home')).dy),
      );
      c.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(find.byTooltip('Settings'), findsOneWidget);
    });

    testWidgets('an emphasized link keeps its badge whole', (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            entries: const [],
            footerEntries: [
              DrawerLink(
                id: 'create',
                icon: Icons.add,
                label: 'Create',
                emphasized: true,
                badge: const DrawerBadge.count(3),
                onTap: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      Rect around(Type type) => tester.getRect(
            find
                .ancestor(of: find.text('3'), matching: find.byType(type))
                .first,
          );
      // The badge ends inside the room its row clips to; the outline used to
      // push it 2 px past the edge.
      expect(
        around(Container).right,
        lessThanOrEqualTo(around(ClipRect).right),
      );
    });

    testWidgets('railOverflow.menu moves what does not fit behind "More"',
        (tester) async {
      tester.view.physicalSize = const Size(800, 320);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            showSearch: false,
            theme: const DrawerRailTheme(railOverflow: DrawerRailOverflow.menu),
            entries: [for (var i = 0; i < 12; i++) _link('Item $i')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('More'), findsOneWidget);
      expect(find.byTooltip('Item 11'), findsNothing);
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      expect(find.text('Item 11'), findsOneWidget);
    });

    testWidgets('dynamicWidth narrows the panel to its entries',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(
            controller: c,
            showSearch: false,
            theme: const DrawerRailTheme(dynamicWidth: true),
            entries: [_link('Home', icon: Icons.home)],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final width = tester.getSize(find.byType(DrawerRail)).width;
      expect(width, lessThan(300));
      expect(width, greaterThan(76));
    });

    testWidgets('wrapLabels lets a long label take more than one line',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      const long = 'A label far too long to fit on a single line of the panel';
      Future<double> height(bool wrap) async {
        await tester.pumpWidget(
          _wrap(
            DrawerRail(
              controller: c,
              theme: DrawerRailTheme(wrapLabels: wrap),
              entries: [_link(long)],
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.text(long)).height;
      }

      expect(await height(true), greaterThan(await height(false)));
    });

    testWidgets('a text-only link shows its initial in the rail',
        (tester) async {
      final c = DrawerRailController(collapsed: true);
      addTearDown(c.dispose);
      await tester.pumpWidget(
        _wrap(
          DrawerRail(controller: c, entries: [_link('reports', icon: null)]),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('R'), findsOneWidget);
    });
  });

  group('DrawerRailShellBar', () {
    Future<DrawerRailController> pumpShell(
      WidgetTester tester, {
      DrawerCollapseButton button = DrawerCollapseButton.toggle,
      DrawerRailTheme? theme,
    }) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: DrawerRailShellBar(
              controller: c,
              collapseButton: button,
              theme: theme,
              title: const Text('My app'),
              actions: [
                IconButton(
                  tooltip: 'Help',
                  icon: const Icon(Icons.help_outline),
                  onPressed: () {},
                ),
              ],
            ),
            body: Row(
              children: [
                DrawerRail(
                  controller: c,
                  theme: theme,
                  entries: [_link('Home', icon: Icons.home)],
                  collapseButton: DrawerCollapseButton.none,
                ),
                const Expanded(child: SizedBox.expand()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('its menu button collapses and expands the drawer',
        (tester) async {
      final c = await pumpShell(tester);
      // The bar's button is the only one: the drawer has none of its own.
      expect(find.byTooltip('Collapse'), findsOneWidget);
      await tester.tap(find.byTooltip('Collapse'));
      await tester.pumpAndSettle();
      expect(c.collapsed, isTrue);
      await tester.tap(find.byTooltip('Expand'));
      await tester.pumpAndSettle();
      expect(c.collapsed, isFalse);
      expect(find.text('My app'), findsOneWidget);
      expect(find.byTooltip('Help'), findsOneWidget);
    });

    testWidgets('it offers the mode menu too', (tester) async {
      final c = await pumpShell(tester, button: DrawerCollapseButton.menu);
      await tester.tap(find.byTooltip('Sidebar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Expand on hover'));
      await tester.pumpAndSettle();
      expect(c.mode, DrawerRailMode.expandOnHover);
      expect(c.railCollapsed, isTrue);
    });

    testWidgets('its menu button sits over a right-side rail', (tester) async {
      await pumpShell(
        tester,
        theme: const DrawerRailTheme(position: DrawerRailPosition.right),
      );
      expect(
        tester.getCenter(find.byTooltip('Collapse')).dx,
        greaterThan(tester.getCenter(find.byTooltip('Help')).dx),
      );
    });

    testWidgets('right to left, its menu button sits over the rail',
        (tester) async {
      final c = DrawerRailController();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              appBar: DrawerRailShellBar(
                controller: c,
                title: const Text('My app'),
              ),
              body: DrawerRailLayout(
                drawer: DrawerRail(
                  controller: c,
                  entries: [_link('Home', icon: Icons.home)],
                  collapseButton: DrawerCollapseButton.none,
                ),
                body: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final drawer = tester.getRect(find.byType(DrawerRail));
      final menu = tester.getCenter(find.byTooltip('Collapse'));
      expect(drawer.left, greaterThan(0), reason: 'the start is the right');
      expect(menu.dx, greaterThan(drawer.left));
    });

    testWidgets("it takes the drawer's colors", (tester) async {
      await pumpShell(
        tester,
        theme: const DrawerRailTheme(
          backgroundColor: Color(0xFF0A1F5C),
          labelColor: Colors.white,
        ),
      );
      final bar = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(DrawerRailShellBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((bar.decoration as BoxDecoration).color, const Color(0xFF0A1F5C));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text('My app'))
            .text
            .style!
            .color,
        Colors.white,
      );
    });

    testWidgets('in Scaffold.appBar it sits below the status bar',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 24),
            ),
            child: child!,
          ),
          home: const Scaffold(
            appBar: DrawerRailShellBar(title: Text('My app')),
          ),
        ),
      );
      expect(tester.getSize(find.byType(DrawerRailShellBar)).height, 52 + 24);
      expect(tester.getTopLeft(find.text('My app')).dy, greaterThan(24));
      // No controller, no menu button.
      expect(find.byTooltip('Collapse'), findsNothing);
    });

    testWidgets('its menu button sits over the rail icons', (tester) async {
      final c = await pumpShell(tester);
      c.setCollapsed(true);
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.byTooltip('Expand')).dx,
        moreOrLessEquals(tester.getCenter(find.byIcon(Icons.home)).dx),
      );
    });

    testWidgets('with no drawer to control, it starts at the logo',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: DrawerRailShellBar(
              logo: FlutterLogo(key: Key('logo')),
              actions: [Icon(Icons.help_outline, key: Key('help'))],
            ),
          ),
        ),
      );
      expect(find.byTooltip('Collapse'), findsNothing);
      expect(find.byTooltip('Sidebar'), findsNothing);
      final logo = tester.getRect(find.byKey(const Key('logo')));
      final help = tester.getRect(find.byKey(const Key('help')));
      expect(logo.left, greaterThan(0), reason: 'a gutter before it');
      expect(logo.left, lessThan(40));
      // With no title or search, the actions still go to the far end.
      expect(help.right, greaterThan(800 - 40));
    });

    testWidgets('a short title leaves no gap after the actions',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            appBar: DrawerRailShellBar(
              title: Text('Chat'),
              search: TextField(),
              actions: [Icon(Icons.help_outline, key: Key('help'))],
            ),
          ),
        ),
      );
      expect(
        tester.getRect(find.byKey(const Key('help'))).right,
        greaterThan(800 - 40),
      );
    });

    testWidgets('on a phone, search folds into a button', (tester) async {
      Future<void> pumpAt(double width) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          const MaterialApp(
            home: Scaffold(
              appBar: DrawerRailShellBar(
                title: Text('My app'),
                search: TextField(key: Key('q')),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      addTearDown(tester.view.reset);
      await pumpAt(1024);
      expect(find.byKey(const Key('q')), findsOneWidget);
      expect(find.byTooltip('Search'), findsNothing);

      await pumpAt(390);
      expect(find.byKey(const Key('q')), findsNothing);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('q')), findsOneWidget);
      expect(find.text('My app'), findsNothing, reason: 'across the bar');
      expect(tester.testTextInput.hasAnyClients, isTrue, reason: 'focused');

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('q')), findsNothing);
      expect(find.text('My app'), findsOneWidget);
    });
  });

  group('responsive', () {
    testWidgets('v2 leaves room above the search when there is no header',
        (tester) async {
      Future<double> gap(DrawerRailDesign design) async {
        final c = DrawerRailController();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRail(
              controller: c,
              theme: DrawerRailTheme(design: design),
              entries: [_link('Home')],
              collapseButton: DrawerCollapseButton.none,
            ),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getTopLeft(find.byType(TextField)).dy -
            tester.getTopLeft(find.byType(DrawerRail)).dy;
      }

      expect(await gap(DrawerRailDesign.v1), 0, reason: "0.9's flush top");
      expect(await gap(DrawerRailDesign.v2), 12);
    });

    test('v3 has a cozy density for touch screens', () {
      final cozy = DrawerRailTheme.version(DrawerRailDesign.v3, cozy: true);
      expect(cozy.railItemHeight, 44);
      expect(cozy.itemPadding.vertical, 28);
      expect(DrawerRailTheme.version(DrawerRailDesign.v3).railItemHeight, 32);
    });

    group('DrawerRailLayout', () {
      Future<DrawerRailController> pumpLayout(
        WidgetTester tester,
        double width,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = DrawerRailController();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(controller: c, entries: [_link('Home')]),
              body: const SizedBox.expand(key: Key('body')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return c;
      }

      Finder scrim() => find.descendant(
            of: find.byType(DrawerRailLayout),
            matching: find.byType(ModalBarrier),
          );

      double scrimOpacity() => (find
              .ancestor(of: scrim(), matching: find.byType(AnimatedOpacity))
              .evaluate()
              .first
              .widget as AnimatedOpacity)
          .opacity;

      testWidgets('wide, the drawer sits beside the body', (tester) async {
        await pumpLayout(tester, 1000);
        expect(tester.getTopLeft(find.byKey(const Key('body'))).dx, 300);
        expect(scrim(), findsNothing);
      });

      testWidgets('wide, a hover peek opens over the page, not beside it',
          (tester) async {
        tester.view.physicalSize = const Size(1000, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var tapped = 0;
        final c = DrawerRailController(collapsed: true);
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(
                controller: c,
                theme: DrawerRailTheme.hoverAdaptive(),
                entries: [
                  DrawerLink(
                    id: 'Home',
                    icon: Icons.home,
                    label: 'Home',
                    onTap: (_) => tapped++,
                  ),
                ],
              ),
              body: const SizedBox.expand(key: Key('body')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        double page() => tester.getTopLeft(find.byKey(const Key('body'))).dx;
        expect(page(), 76);

        final gesture = await _hover(tester, find.byIcon(Icons.home));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 40));
          expect(page(), 76, reason: 'frame $i');
        }
        await tester.pumpAndSettle();
        expect(c.hoverPeeking, isTrue);
        expect(tester.getSize(find.byType(DrawerRail)).width, 300);
        // The panel over the page takes the pointer across its whole width.
        await tester.tapAt(Offset(250, tester.getCenter(find.text('Home')).dy));
        expect(tapped, 1);

        await gesture.moveTo(const Offset(700, 400));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();
        expect(page(), 76);
        expect(tester.getSize(find.byType(DrawerRail)).width, 76);
      });

      for (final rtl in [false, true]) {
        testWidgets(
            'wide, a peek opens over the page on the right too '
            '(rtl: $rtl)', (tester) async {
          tester.view.physicalSize = const Size(1000, 800);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final c = DrawerRailController(collapsed: true);
          addTearDown(c.dispose);
          await tester.pumpWidget(
            _wrap(
              Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: DrawerRailLayout(
                  drawer: DrawerRail(
                    controller: c,
                    theme: DrawerRailTheme.hoverAdaptive(
                      base: const DrawerRailTheme(
                        position: DrawerRailPosition.right,
                      ),
                    ),
                    entries: [_link('Home', icon: Icons.home)],
                  ),
                  body: const SizedBox.expand(key: Key('body')),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          Rect page() => tester.getRect(find.byKey(const Key('body')));
          Rect drawer() => tester.getRect(find.byType(DrawerRail));
          // A Row puts the drawer at its end: the right, or the left in RTL.
          final onRight = !rtl;
          expect(page().width, 1000 - 76);
          expect(drawer().left, onRight ? 1000 - 76 : 0);

          await _hover(tester, find.byIcon(Icons.home));
          await tester.pump(const Duration(milliseconds: 200));
          await tester.pumpAndSettle();
          expect(c.hoverPeeking, isTrue);
          expect(page().width, 1000 - 76, reason: 'the page stays put');
          expect(drawer().width, 300);
          expect(drawer().left, onRight ? 1000 - 300 : 0);
        });
      }

      testWidgets('wide, a panel hover hid comes back over the page',
          (tester) async {
        tester.view.physicalSize = const Size(1000, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = DrawerRailController();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(
                controller: c,
                theme: DrawerRailTheme.hoverAdaptive(),
                entries: [_link('Home', icon: Icons.home)],
              ),
              body: const SizedBox.expand(key: Key('body')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        double page() => tester.getTopLeft(find.byKey(const Key('body'))).dx;
        expect(page(), 300);

        final gesture = await _hover(tester, find.byIcon(Icons.home));
        await gesture.moveTo(const Offset(700, 400));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pumpAndSettle();
        expect(c.hoverHidden, isTrue);
        expect(page(), 76, reason: 'hiding it gives the page the room');

        await gesture.moveTo(tester.getCenter(find.byIcon(Icons.home)));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();
        expect(c.hoverPeeking, isTrue);
        expect(c.collapsed, isFalse, reason: 'hover never pins');
        expect(tester.getSize(find.byType(DrawerRail)).width, 300);
        expect(page(), 76);

        // Pinning it open gives the room back to the panel.
        c.setCollapsed(false);
        await tester.pumpAndSettle();
        expect(page(), 300);
      });

      testWidgets(
          'wide, a page shorter than the screen stays centred, as in '
          'a Row', (tester) async {
        tester.view.physicalSize = const Size(1000, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = DrawerRailController();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(controller: c, entries: [_link('Home')]),
              body: const SizedBox(height: 100, key: Key('body')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final page = tester.getRect(find.byKey(const Key('body')));
        expect(page.top, 350);
        expect(page.width, 1000 - 300);
      });

      testWidgets('crossing the breakpoint keeps the page', (tester) async {
        tester.view.physicalSize = const Size(1000, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = DrawerRailController();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(controller: c, entries: [_link('Home')]),
              body:
                  const Center(child: SizedBox(width: 200, child: TextField())),
            ),
          ),
        );
        await tester.enterText(find.byType(TextField).last, 'draft');
        tester.view.physicalSize = const Size(500, 800);
        await tester.pumpAndSettle();
        expect(find.text('draft'), findsOneWidget);
      });

      testWidgets('on a phone, the panel opens over the body', (tester) async {
        final c = await pumpLayout(tester, 400);
        // The body keeps the rail's width beside it, not the panel's.
        expect(tester.getTopLeft(find.byKey(const Key('body'))).dx, 76);
        expect(scrimOpacity(), 1);

        await tester.tapAt(const Offset(380, 400));
        await tester.pumpAndSettle();
        expect(c.collapsed, isTrue);
        expect(scrimOpacity(), 0);
        expect(tester.getTopLeft(find.byKey(const Key('body'))).dx, 76);
      });

      testWidgets('on the right, the body keeps the rail beside its end',
          (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = DrawerRailController();
        addTearDown(c.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(
                controller: c,
                entries: [_link('Home')],
                theme: const DrawerRailTheme(
                  position: DrawerRailPosition.right,
                ),
              ),
              body: const SizedBox.expand(key: Key('body')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final body = tester.getRect(find.byKey(const Key('body')));
        expect(body.left, 0);
        expect(body.right, 400 - 76);
        expect(scrimOpacity(), 1);
        expect(tester.getRect(find.byType(DrawerRail)).right, 400);
      });

      testWidgets('while the panel is open over it, Tab cannot reach the page',
          (tester) async {
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final c = DrawerRailController();
        addTearDown(c.dispose);
        final page = FocusNode();
        addTearDown(page.dispose);
        await tester.pumpWidget(
          _wrap(
            DrawerRailLayout(
              drawer: DrawerRail(controller: c, entries: [_link('Home')]),
              body: Focus(focusNode: page, child: const SizedBox.expand()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(page.canRequestFocus, isFalse, reason: 'under the scrim');
        c.setCollapsed(true);
        await tester.pumpAndSettle();
        expect(page.canRequestFocus, isTrue);
      });

      testWidgets('crossing the breakpoint keeps what was typed',
          (tester) async {
        await pumpLayout(tester, 1000);
        await tester.enterText(find.byType(TextField), 'Hom');
        await tester.pump();
        tester.view.physicalSize = const Size(400, 800);
        await tester.pumpAndSettle();
        expect(find.widgetWithText(TextField, 'Hom'), findsOneWidget);
      });
    });
  });
}
