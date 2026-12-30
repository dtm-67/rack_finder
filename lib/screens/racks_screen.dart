import '../l10n/app_localizations.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../inventory.dart';
import '../models.dart';
import '../theme.dart';
import 'common.dart';
import 'layout_dialog.dart';
import 'parts_screen.dart';

/// All racks. Each tile is a small drawing of its rows, filled where there
/// is stock.
class RacksScreen extends StatelessWidget {
  const RacksScreen({super.key, required this.inventory});

  final Inventory inventory;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final layout = inventory.layout;
    final used = <int, Set<String>>{};
    for (final part in inventory.parts) {
      for (final s in part.stock) {
        (used[s.code.rack] ??= {}).add(s.code.level);
      }
    }
    // Stock beyond the largest layout, from old versions, must stay reachable.
    final racks = {
      for (var r = 1; r <= layout.racks; r++) r,
      ...used.keys,
    }.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScreenTitle(l.navRacks, l.racksHelp(layout.lastLevel)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: OutlinedButton.icon(
            onPressed: () => showLayoutDialog(context, inventory),
            icon: const Icon(Icons.tune),
            label: Text(l.rackLayout),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 6,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              // Taller tiles for more rows, so each row stays visible.
              mainAxisExtent: 96 + (math.max(layout.rows, 4) - 7) * 7.5,
            ),
            itemCount: racks.length,
            itemBuilder: (context, i) =>
                _RackTile(inventory, racks[i], used[racks[i]] ?? const {}),
          ),
        ),
      ],
    );
  }
}

class _RackTile extends StatelessWidget {
  const _RackTile(this.inventory, this.rack, this.used);

  final Inventory inventory;
  final int rack;
  final Set<String> used;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: used.isEmpty
          ? l.rackEmpty(rack)
          : l.rackFilled(rack, (used.toList()..sort()).join(', ')),
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => RackScreen(inventory, rack),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '$rack',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFeatures: tabular,
                    color: used.isEmpty
                        ? colors.onSurfaceVariant
                        : colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                for (final level in inventory.layout.levels)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(top: 2),
                      decoration: BoxDecoration(
                        color: used.contains(level)
                            ? amber
                            : colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One rack drawn as its rows, A at the top.
class RackScreen extends StatelessWidget {
  const RackScreen(this.inventory, this.rack, {super.key});

  final Inventory inventory;
  final int rack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).rackTitle(rack))),
      body: ListenableBuilder(
        listenable: inventory,
        builder: (context, _) {
          final shelves = <String, List<Part>>{
            for (final level in inventory.layout.levels) level: [],
          };
          for (final part in inventory.parts) {
            for (final s in part.stock.where((s) => s.code.rack == rack)) {
              (shelves[s.code.level] ??= []).add(part);
            }
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Panel([
                for (final MapEntry(key: level, value: parts)
                    in shelves.entries)
                  _Shelf(inventory, RackCode(rack, level), parts),
              ]),
            ],
          );
        },
      ),
    );
  }
}

class _Shelf extends StatelessWidget {
  const _Shelf(this.inventory, this.code, this.parts);

  final Inventory inventory;
  final RackCode code;
  final List<Part> parts;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 72),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 0, 0),
            child: BinLabel(code, large: true),
          ),
          Expanded(
            child: parts.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 26, 16, 0),
                    child: Text(
                      AppLocalizations.of(context).empty,
                      style: TextStyle(color: muted),
                    ),
                  )
                : Column(
                    children: [
                      for (final p in parts) PartTile(inventory, p, at: code),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
