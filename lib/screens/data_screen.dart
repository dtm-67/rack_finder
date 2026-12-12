import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../csv.dart';
import '../inventory.dart';
import '../models.dart';
import '../sample_data.dart';
import 'common.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key, required this.inventory});

  final Inventory inventory;

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final _text = TextEditingController();
  String _report = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final result = parseStockCsv(_text.text);
    await widget.inventory.importRows(result.rows);
    if (!mounted) return;
    if (result.errors.isEmpty && result.rows.isNotEmpty) _text.clear();
    setState(
      () => _report = [
        'Imported ${plural(result.rows.length, 'row')}',
        ...result.errors,
      ].join('\n'),
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(
      ClipboardData(text: toStockCsv(widget.inventory.parts)),
    );
    if (mounted) {
      setState(() => _report = 'Stock copied. Paste it somewhere safe.');
    }
  }

  Future<void> _deleteAll() async {
    if (!await confirm(
      context,
      'Delete all stock?',
      'This removes every part from this device. It cannot be undone.',
    )) {
      return;
    }
    await widget.inventory.deleteAll();
    if (mounted) setState(() => _report = 'All stock deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final empty = widget.inventory.parts.isEmpty;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const ScreenTitle('Data', 'Import, back up or clear your stock'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Paste rows from a spreadsheet, in this order',
                style: muted,
              ),
              const SizedBox(height: 4),
              const Text(csvHeader, style: TextStyle(fontFamily: 'monospace')),
              const SizedBox(height: 4),
              Text(
                'The last three are optional. Racks go from 1 to '
                '${RackCode.rackCount}, rows A to G, like 14B.',
                style: muted,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                minLines: 5,
                maxLines: 10,
                decoration: const InputDecoration(hintText: 'Paste here'),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _import, child: const Text('Import')),
              if (_report.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(_report),
                ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: empty ? null : _copy,
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copy backup (CSV)'),
              ),
              const SizedBox(height: 8),
              if (empty)
                OutlinedButton.icon(
                  onPressed: () => widget.inventory.importRows(
                    parseStockCsv(sampleCsv).rows,
                  ),
                  icon: const Icon(Icons.science_outlined),
                  label: const Text('Load sample data'),
                )
              else
                TextButton.icon(
                  onPressed: _deleteAll,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete all stock'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
