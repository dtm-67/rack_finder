import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rack_finder/inventory.dart';
import 'package:rack_finder/language.dart';
import 'package:rack_finder/main.dart';
import 'package:rack_finder/models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('the app switches to Hindi and remembers it', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final inventory = (await tester.runAsync(
      () => Inventory.open(path: inMemoryDatabasePath, seed: false),
    ))!;
    await tester.pumpWidget(RackFinderApp(inventory: inventory));
    await tester.pumpAndSettle();
    expect(find.text('Add a part'), findsOneWidget);

    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('बैकअप फ़ाइल सेव करें'), findsOneWidget);

    appLocale.value = null;
    await tester.runAsync(loadLanguage);
    expect(appLocale.value?.languageCode, 'hi');
    await tester.runAsync(inventory.close);
  });

  testWidgets('a phone set to Hindi gets Hindi', (tester) async {
    appLocale.value = null;
    tester.platformDispatcher.localesTestValue = [const Locale('hi', 'IN')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final inventory = (await tester.runAsync(
      () => Inventory.open(path: inMemoryDatabasePath, seed: false),
    ))!;
    await tester.pumpWidget(RackFinderApp(inventory: inventory));
    await tester.pumpAndSettle();
    expect(find.text('होम'), findsOneWidget);
    await tester.runAsync(inventory.close);
  });

  test('dates have Hindi month names', () {
    final at = DateTime(2026, 12, 12, 18, 5);
    expect(formatWhen(at), '12 Dec 2026, 6:05 pm');
    expect(formatWhen(at, hindi: true), '12 दिस 2026, 6:05 pm');
  });
}
