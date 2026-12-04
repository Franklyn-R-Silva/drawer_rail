import 'package:drawer_rail/drawer_rail.dart';
import 'package:drawer_rail_example/main.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('example renders the drawer and default page', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    // The header logo and a couple of entries are visible.
    expect(find.text('drawer_rail'), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('the accordion switch keeps one group open', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ExampleApp());

    await tester.tap(find.text('Accordion groups'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    // A closed group's children stay in the tree, so ask the controller.
    final controller =
        tester.widget<DrawerRail>(find.byType(DrawerRail)).controller;
    expect(controller.accordion, isTrue);
    expect(controller.isGroupExpanded('reports'), isTrue);
    expect(controller.isGroupExpanded('services'), isFalse);
  });
}
