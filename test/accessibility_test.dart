import 'package:drawer_rail/drawer_rail.dart';
// Flutter 3.50 moved this to package:material_ui; kept while the package
// supports older Flutter versions.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Flutter's built-in accessibility guidelines, run against the drawer as an app
// ships it: default theme and labels, a selected link, both kinds of badge and
// an open group.
void main() {
  List<DrawerEntry> entries() => [
        const DrawerSection('Main'),
        DrawerLink(
          id: 'dashboard',
          icon: Icons.dashboard_outlined,
          label: 'Dashboard',
          onTap: (_) {},
        ),
        DrawerLink(
          id: 'analytics',
          icon: Icons.bar_chart_rounded,
          label: 'Analytics',
          badge: const DrawerBadge.text('New'),
          onTap: (_) {},
        ),
        DrawerLink(
          id: 'payments',
          icon: Icons.account_balance_wallet_outlined,
          label: 'Payments',
          badge: const DrawerBadge.count(4),
          onTap: (_) {},
        ),
        const DrawerSection('Workspace'),
        DrawerGroup(
          id: 'reports',
          icon: Icons.insert_chart_outlined_rounded,
          label: 'Reports',
          children: [
            DrawerLink(
              id: 'sales',
              icon: Icons.attach_money_rounded,
              label: 'Sales',
              onTap: (_) {},
            ),
          ],
        ),
      ];

  Future<void> pumpDrawer(WidgetTester tester, {bool collapsed = false}) async {
    final controller = DrawerRailController(
      collapsed: collapsed,
      selectedId: 'dashboard',
      initiallyExpanded: {'reports'},
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              DrawerRail(controller: controller, entries: entries()),
              const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
      'the panel: every tappable control is labeled and meets the iOS tap '
      'target', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpDrawer(tester);

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('the panel: text meets the contrast guideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpDrawer(tester);

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('the search field: the clear button is labeled', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpDrawer(tester);
    await tester.enterText(find.byType(TextField), 'sales');
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  // In the rail the tooltip is the button's only label.
  testWidgets(
      'the rail: every icon button is labeled and meets the Android and iOS '
      'tap targets', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpDrawer(tester, collapsed: true);

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}
