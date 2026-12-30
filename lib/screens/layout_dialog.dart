import '../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../inventory.dart';
import '../models.dart';

Future<void> showLayoutDialog(BuildContext context, Inventory inventory) =>
    showDialog<void>(context: context, builder: (_) => LayoutDialog(inventory));

/// Sets how many racks the shop has and which row is the last on each.
class LayoutDialog extends StatefulWidget {
  const LayoutDialog(this.inventory, {super.key});

  final Inventory inventory;

  @override
  State<LayoutDialog> createState() => _LayoutDialogState();
}

class _LayoutDialogState extends State<LayoutDialog> {
  late final _racks = TextEditingController(
    text: '${widget.inventory.layout.racks}',
  );
  late int _rows = widget.inventory.layout.rows;
  String? _racksError;
  String? _problem;
  bool _saving = false;

  @override
  void dispose() {
    _racks.dispose();
    super.dispose();
  }

  void _clearErrors() {
    _racksError = null;
    _problem = null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l = AppLocalizations.of(context);
    final layout = RackLayout.tryCreate(
      int.tryParse(_racks.text.trim()),
      _rows,
    );
    if (layout == null) {
      setState(() => _racksError = l.racksRange(RackLayout.maxRacks));
      return;
    }
    setState(() {
      _clearErrors();
      _saving = true;
    });
    try {
      await widget.inventory.setLayout(layout);
      if (mounted) Navigator.pop(context);
    } on LayoutInUse catch (e) {
      if (!mounted) return;
      // Enough to start with. A whole shop would not fit in the dialog.
      const shown = 8;
      final names = e.places.take(shown).join(', ');
      final more = e.places.length - shown;
      setState(() {
        _saving = false;
        _problem = l.layoutInUse(more > 0 ? l.andMore(names, more) : names);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const all = RackLayout(RackLayout.maxRacks, RackLayout.maxRows);
    return AlertDialog(
      scrollable: true,
      title: Text(l.rackLayout),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.rackLayoutHelp,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _racks,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l.numberOfRacks,
              errorText: _racksError,
            ),
            onChanged: (_) => setState(_clearErrors),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _rows,
            isExpanded: true,
            menuMaxHeight: 320,
            decoration: InputDecoration(labelText: l.lastRow),
            items: [
              for (final (i, level) in all.levels.indexed)
                DropdownMenuItem(value: i + 1, child: Text(level)),
            ],
            onChanged: (rows) => setState(() {
              _rows = rows!;
              _clearErrors();
            }),
          ),
          if (_problem case final problem?) ...[
            const SizedBox(height: 12),
            Text(problem, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}
