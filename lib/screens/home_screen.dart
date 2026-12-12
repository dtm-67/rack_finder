import 'package:flutter/material.dart';

import '../inventory.dart';
import '../models.dart';
import '../theme.dart';
import 'common.dart';
import 'part_form.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.inventory, required this.openTab});

  final Inventory inventory;
  final void Function(int tab) openTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final muted = theme.colorScheme.onSurfaceVariant;
    final parts = inventory.parts;
    final racks = {for (final p in parts) ...p.stock.map((s) => s.code.rack)};
    final qty = parts.fold(0, (sum, p) => sum + p.totalQty);
    final value = parts.fold(
      0.0,
      (sum, p) => sum + (p.price ?? 0) * p.totalQty,
    );
    final unpriced = parts.where((p) => p.price == null).length;

    Widget row(IconData icon, String label, VoidCallback onTap) => ListTile(
      leading: Icon(icon, color: muted),
      title: Text(label),
      trailing: Icon(Icons.chevron_right, color: muted),
      onTap: onTap,
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const ScreenTitle(
          'Rack Finder',
          'Spare parts, and where they are kept',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Panel([
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stock value',
                        style: text.bodyMedium?.copyWith(color: muted),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        child: Text(
                          formatRupees(value),
                          style: text.displaySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: tabular,
                          ),
                        ),
                      ),
                      if (unpriced > 0)
                        Text(
                          'Leaves out ${plural(unpriced, 'part')} with no price',
                          style: text.bodySmall?.copyWith(color: muted),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      _Stat('Parts', '${parts.length}'),
                      _Stat('Pieces', '$qty'),
                      _Stat(
                        'Racks used',
                        '${racks.length} of ${RackCode.rackCount}',
                      ),
                    ],
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => openPartForm(context, inventory),
                icon: const Icon(Icons.add),
                label: const Text('Add a part'),
              ),
              const SizedBox(height: 16),
              Panel([
                row(Icons.search, 'Find a part', () => openTab(1)),
                row(Icons.shelves, 'Browse racks', () => openTab(2)),
              ]),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label, value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(fontFeatures: tabular),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
