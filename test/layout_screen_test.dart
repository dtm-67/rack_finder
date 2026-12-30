import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rack_finder/inventory.dart';
import 'package:rack_finder/language.dart';
import 'package:rack_finder/main.dart';
import 'package:rack_finder/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  Future<Inventory> start(
    WidgetTester tester, {
    RackLayout layout = RackLayout.standard,
    String language = 'en',
    Part? part,
  }) async {
    // A small phone. Text that does not fit fails the test.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = Locale(language);
    addTearDown(() => appLocale.value = null);
    final inventory = (await tester.runAsync(() async {
      final i = await Inventory.open(path: inMemoryDatabasePath, seed: false);
      await i.setLayout(layout);
      if (part != null) await i.save(part);
      return i;
    }))!;
    await tester.pumpWidget(RackFinderApp(inventory: inventory));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shelves).last);
    await tester.pumpAndSettle();
    return inventory;
  }

  /// Presses a button that writes to the database.
  Future<void> press(WidgetTester tester, String label) async {
    await tester.runAsync(() async {
      await tester.tap(find.text(label));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  for (final language in ['en', 'hi']) {
    for (final layout in const [RackLayout(1, 1), RackLayout(99, 12)]) {
      testWidgets(
        '${layout.racks} racks of ${layout.rows} rows fit, in $language',
        (tester) async {
          final inventory = await start(
            tester,
            layout: layout,
            language: language,
          );
          final last = find.text('${layout.racks}');
          await tester.scrollUntilVisible(
            last,
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(last);
          await tester.pumpAndSettle();
          final bottom = find.text('${layout.racks}${layout.lastLevel}');
          await tester.scrollUntilVisible(
            bottom,
            200,
            scrollable: find.byType(Scrollable).last,
          );
          expect(bottom, findsOneWidget);
          await tester.runAsync(inventory.close);
        },
      );
    }
  }

  testWidgets('the layout can be changed from the Racks screen', (
    tester,
  ) async {
    final inventory = await start(tester);
    await tester.tap(find.text('Rack layout'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '100');
    await press(tester, 'Save');
    expect(find.text('Enter a number from 1 to 99'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '5');
    await tester.tap(find.text('G'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C').last);
    await tester.pumpAndSettle();
    await press(tester, 'Save');

    expect(find.byType(AlertDialog), findsNothing);
    expect(inventory.layout, const RackLayout(5, 3));
    expect(find.textContaining('Rows A to C'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('6'), findsNothing);
    await tester.runAsync(inventory.close);
  });

  testWidgets('says which places are in the way', (tester) async {
    final inventory = await start(
      tester,
      part: Part(
        partNo: 'A',
        name: 'Everywhere',
        stock: [for (var r = 21; r <= 30; r++) StockLine(RackCode(r, 'A'), 0)],
      ),
    );
    await tester.tap(find.text('Rack layout'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '20');
    await press(tester, 'Save');
    expect(find.textContaining('21A, 22A'), findsOneWidget);
    expect(find.textContaining('28A and 2 more'), findsOneWidget);
    expect(inventory.layout, RackLayout.standard);
    await tester.runAsync(inventory.close);
  });
}
