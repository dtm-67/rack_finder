import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../inventory.dart';
import '../models.dart';
import '../theme.dart';
import 'common.dart';
import 'part_form.dart';

Future<void> openPart(BuildContext context, Inventory inventory, int id) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => PartScreen(inventory, id)),
    );

/// One part: take stock in or out at each location, and see what changed.
class PartScreen extends StatelessWidget {
  const PartScreen(this.inventory, this.id, {super.key});

  final Inventory inventory;
  final int id;

  Part? get _part => inventory.parts.where((p) => p.id == id).firstOrNull;

  Future<void> _edit(BuildContext context, Part part) async {
    await openPartForm(context, inventory, part: part);
    // The form can delete the part, which leaves nothing to show here.
    if (_part == null && context.mounted) Navigator.pop(context);
  }

  Future<void> _move(
    BuildContext context,
    StockLine line, {
    required bool out,
  }) async {
    final count = await showDialog<int>(
      context: context,
      builder: (_) => _CountDialog(line, out: out),
    );
    if (count == null) return;
    try {
      await inventory.move(id, line.code, out ? -count : count);
    } on NotEnoughStock catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Only ${e.available} on this shelf')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: inventory,
    builder: (context, _) {
      final part = _part;
      if (part == null) return const Scaffold();
      final theme = Theme.of(context);
      final text = theme.textTheme;
      final muted = text.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      );
      final history = inventory.history(id);
      return Scaffold(
        appBar: AppBar(
          title: const Text('Part'),
          actions: [
            IconButton(
              tooltip: 'Edit part',
              onPressed: () => _edit(context, part),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              part.name,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              [
                part.partNo,
                if (part.brand.isNotEmpty) part.brand,
                if (part.price != null) formatRupees(part.price!),
              ].join('  ·  '),
              style: muted,
            ),
            if (part.models.isNotEmpty)
              Text('Fits ${part.models}', style: muted),
            const SizedBox(height: 16),
            Panel([
              for (final line in part.stock)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      BinLabel(line.code, large: true),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          '${line.qty}',
                          style: text.headlineSmall?.copyWith(
                            fontFeatures: tabular,
                          ),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: line.qty == 0
                            ? null
                            : () => _move(context, line, out: true),
                        child: const Text('Out'),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: () => _move(context, line, out: false),
                        child: const Text('In'),
                      ),
                    ],
                  ),
                ),
            ]),
            const SizedBox(height: 24),
            Text('History', style: text.titleMedium),
            const SizedBox(height: 8),
            if (history.isEmpty)
              Text('No changes yet', style: muted)
            else
              Panel([for (final m in history) _Entry(m)]),
          ],
        ),
      );
    },
  );
}

class _Entry extends StatelessWidget {
  const _Entry(this.movement);

  final Movement movement;

  @override
  Widget build(BuildContext context) {
    final change = movement.change;
    return ListTile(
      leading: BinLabel(movement.code),
      title: Text(switch (movement.reason) {
        MoveReason.stockIn => 'Stock in',
        MoveReason.stockOut => 'Stock out',
        MoveReason.adjust => 'Corrected',
      }),
      subtitle: Text(formatWhen(movement.at)),
      trailing: Text(
        change > 0 ? '+$change' : '−${-change}',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontFeatures: tabular),
      ),
    );
  }
}

/// Asks how many pieces to take in or out.
class _CountDialog extends StatefulWidget {
  const _CountDialog(this.line, {required this.out});

  final StockLine line;
  final bool out;

  @override
  State<_CountDialog> createState() => _CountDialogState();
}

class _CountDialogState extends State<_CountDialog> {
  final _text = TextEditingController(text: '1');
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _step(int by) {
    final next = (int.tryParse(_text.text) ?? 0) + by;
    if (next < 1 || (widget.out && next > widget.line.qty)) return;
    setState(() {
      _text.text = '$next';
      _error = null;
    });
  }

  void _done() {
    final count = int.tryParse(_text.text) ?? 0;
    if (count < 1) {
      setState(() => _error = 'Enter 1 or more');
    } else if (widget.out && count > widget.line.qty) {
      setState(() => _error = 'Only ${widget.line.qty} on this shelf');
    } else {
      Navigator.pop(context, count);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('${widget.out ? 'Take out of' : 'Add to'} ${widget.line.code}'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${widget.line.qty} on the shelf now'),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              tooltip: 'One less',
              onPressed: () => _step(-1),
              icon: const Icon(Icons.remove),
            ),
            Expanded(
              child: TextField(
                controller: _text,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                decoration: InputDecoration(errorText: _error),
                onSubmitted: (_) => _done(),
              ),
            ),
            IconButton(
              tooltip: 'One more',
              onPressed: () => _step(1),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _done,
        child: Text(widget.out ? 'Take out' : 'Add'),
      ),
    ],
  );
}
