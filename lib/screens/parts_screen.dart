import 'package:flutter/material.dart';

import '../inventory.dart';
import '../models.dart';
import '../theme.dart';
import 'common.dart';
import 'part_form.dart';
import 'part_screen.dart';

class PartsScreen extends StatefulWidget {
  const PartsScreen({super.key, required this.inventory});

  final Inventory inventory;

  @override
  State<PartsScreen> createState() => _PartsScreenState();
}

class _PartsScreenState extends State<PartsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final found = widget.inventory.parts
        .where((p) => p.matches(_query))
        .toList();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openPartForm(context, widget.inventory),
        icon: const Icon(Icons.add),
        label: const Text('Add part'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenTitle('Parts', plural(found.length, 'part')),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Name, part no, truck or rack',
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: found.isEmpty
                ? const Center(child: Text('No parts found'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                    itemCount: found.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) =>
                        Card(child: PartTile(widget.inventory, found[i])),
                  ),
          ),
        ],
      ),
    );
  }
}

class PartTile extends StatelessWidget {
  const PartTile(this.inventory, this.part, {super.key, this.at});

  final Inventory inventory;
  final Part part;

  /// When set, shows the quantity on this shelf instead of the total.
  final RackCode? at;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final muted = theme.colorScheme.onSurfaceVariant;
    final qty = at == null
        ? part.totalQty
        : part.stock.where((s) => s.code == at).fold(0, (n, s) => n + s.qty);
    return InkWell(
      onTap: () => openPart(context, inventory, part.id!),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    part.name,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      part.partNo,
                      if (part.price != null) formatRupees(part.price!),
                    ].join('  ·  '),
                    style: text.bodySmall?.copyWith(
                      color: muted,
                      fontFeatures: tabular,
                    ),
                  ),
                  // On a shelf the location is already known.
                  if (at == null && part.stock.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final s in part.stock) BinLabel(s.code),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$qty',
                  style: text.titleLarge?.copyWith(fontFeatures: tabular),
                ),
                Text('qty', style: text.bodySmall?.copyWith(color: muted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
