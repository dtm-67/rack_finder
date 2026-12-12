import 'language.dart';
import 'l10n/app_localizations.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'inventory.dart';
import 'screens/data_screen.dart';
import 'screens/home_screen.dart';
import 'screens/parts_screen.dart';
import 'screens/racks_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // No web worker: some browsers cannot run SQLite in one, and the data is small.
  if (kIsWeb) databaseFactory = databaseFactoryFfiWebNoWebWorker;
  await loadLanguage();
  // Only the web demo starts with sample data. A phone starts empty.
  try {
    runApp(RackFinderApp(inventory: await Inventory.open(seed: kIsWeb)));
  } catch (error, stack) {
    // Show the reason instead of a blank screen.
    debugPrint('Could not open the stock database: $error\n$stack');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not open the stock database.\n$error'),
            ),
          ),
        ),
      ),
    );
  }
}

class RackFinderApp extends StatelessWidget {
  const RackFinderApp({super.key, required this.inventory});

  final Inventory inventory;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appLocale,
      builder: (context, locale, _) => _app(locale),
    );
  }

  Widget _app(Locale? locale) {
    return MaterialApp(
      title: 'Rack Finder',
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      // Keep a phone-width layout in a desktop browser.
      builder: (context, child) => ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: child,
          ),
        ),
      ),
      home: Shell(inventory: inventory),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.inventory});

  final Inventory inventory;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final inventory = widget.inventory;
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: inventory,
      builder: (context, _) => Scaffold(
        body: SafeArea(
          child: switch (_tab) {
            0 => HomeScreen(
              inventory: inventory,
              openTab: (tab) => setState(() => _tab = tab),
            ),
            1 => PartsScreen(inventory: inventory),
            2 => RacksScreen(inventory: inventory),
            _ => DataScreen(inventory: inventory),
          },
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              label: l.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.build_outlined),
              label: l.navParts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.shelves),
              label: l.navRacks,
            ),
            NavigationDestination(
              icon: const Icon(Icons.swap_vert),
              label: l.navData,
            ),
          ],
        ),
      ),
    );
  }
}
