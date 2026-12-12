import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../backup.dart';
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

  void _show(String message) {
    if (mounted) setState(() => _report = message);
  }

  Future<void> _saveFile() async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final saved = await FilePicker.saveFile(
        fileName: 'rack-finder-$today.json',
        bytes: utf8.encode(encodeBackup(widget.inventory.backup())),
        mimeType: 'application/json',
      );
      // A browser downloads the file and reports no location.
      if (saved != null || kIsWeb) _show('Backup saved');
    } catch (error) {
      _show('Could not save the backup. $error');
    }
  }

  Future<void> _restore() async {
    final Backup backup;
    try {
      final file = await FilePicker.pickFile();
      if (file == null) return;
      backup = decodeBackup(utf8.decode(await file.readAsBytes()));
    } on BadBackup {
      return _show('That file is not a Rack Finder backup.');
    } catch (error) {
      return _show('Could not open the file. $error');
    }
    if (!mounted) return;
    final count = plural(backup.parts.length, 'part');
    final now = widget.inventory.parts.length;
    if (now > 0 &&
        !await confirm(
          context,
          'Replace your stock?',
          'The backup has $count. It replaces the '
              '${plural(now, 'part')} on this device and their history.',
          action: 'Replace',
        )) {
      return;
    }
    try {
      await widget.inventory.restore(backup);
      _show('Restored $count');
    } on BadBackup {
      _show('That backup is damaged. Nothing was changed.');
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
        if (_report.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_report),
              ),
            ),
          ),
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
              const SizedBox(height: 24),
              Text('Backup', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'A backup file holds your stock and its history. Keep a copy '
                'somewhere other than this phone.',
                style: muted,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: empty ? null : _saveFile,
                icon: const Icon(Icons.save_alt),
                label: const Text('Save backup file'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _restore,
                icon: const Icon(Icons.restore),
                label: const Text('Restore from file'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: empty ? null : _copy,
                icon: const Icon(Icons.copy_outlined),
                label: const Text('Copy as spreadsheet (CSV)'),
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
