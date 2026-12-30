import '../l10n/app_localizations.dart';
import '../language.dart';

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
    final l = AppLocalizations.of(context);
    final layout = widget.inventory.layout;
    final result = parseStockCsv(_text.text, layout);
    await widget.inventory.importRows(result.rows);
    if (!mounted) return;
    if (result.errors.isEmpty && result.rows.isNotEmpty) _text.clear();
    setState(
      () => _report = [
        l.rowCount(result.rows.length),
        for (final e in result.errors)
          switch (e.problem) {
            CsvProblem.names => l.errorNames(e.line),
            CsvProblem.qty => l.errorQty(e.line, e.value),
            CsvProblem.rack => l.errorRack(
              e.line,
              e.value,
              layout.racks,
              layout.lastLevel,
              '${layout.example}',
            ),
            CsvProblem.price => l.errorPrice(e.line, e.value),
          },
      ].join('\n'),
    );
  }

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    await Clipboard.setData(
      ClipboardData(text: toStockCsv(widget.inventory.parts)),
    );
    if (mounted) {
      setState(() => _report = l.copied);
    }
  }

  void _show(String message) {
    if (mounted) setState(() => _report = message);
  }

  Future<void> _saveFile() async {
    final l = AppLocalizations.of(context);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final saved = await FilePicker.saveFile(
        fileName: 'rack-finder-$today.json',
        bytes: utf8.encode(encodeBackup(widget.inventory.backup())),
        mimeType: 'application/json',
      );
      // A browser downloads the file and reports no location.
      if (saved != null || kIsWeb) _show(l.backupSaved);
    } catch (error) {
      _show(l.saveFailed('$error'));
    }
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    final Backup backup;
    try {
      final file = await FilePicker.pickFile();
      if (file == null) return;
      backup = decodeBackup(utf8.decode(await file.readAsBytes()));
    } on BadBackup {
      return _show(l.notBackup);
    } catch (error) {
      return _show(l.openFailed('$error'));
    }
    if (!mounted) return;
    final count = backup.parts.length;
    final now = widget.inventory.parts.length;
    if (now > 0 &&
        !await confirm(
          context,
          l.replaceAsk,
          l.replaceMessage(l.partCount(count), l.partCount(now)),
          action: l.replace,
        )) {
      return;
    }
    try {
      await widget.inventory.restore(backup);
      _show(l.restored(count));
    } on BadBackup {
      _show(l.damaged);
    }
  }

  Future<void> _deleteAll() async {
    final l = AppLocalizations.of(context);
    if (!await confirm(context, l.deleteAllAsk, l.deleteAllMessage)) {
      return;
    }
    await widget.inventory.deleteAll();
    if (mounted) setState(() => _report = l.allDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final layout = widget.inventory.layout;
    final empty = widget.inventory.parts.isEmpty;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ScreenTitle(l.navData, l.dataHelp),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SegmentedButton<String>(
            // Each language is named in itself, so it can always be found.
            segments: const [
              ButtonSegment(value: 'en', label: Text('English')),
              ButtonSegment(value: 'hi', label: Text('हिन्दी')),
            ],
            selected: {Localizations.localeOf(context).languageCode},
            onSelectionChanged: (picked) {
              // A message in the old language would look out of place.
              setState(() => _report = '');
              setLanguage(picked.single);
            },
          ),
        ),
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
              Text(l.pasteHelp, style: muted),
              const SizedBox(height: 4),
              const Text(csvHeader, style: TextStyle(fontFamily: 'monospace')),
              const SizedBox(height: 4),
              Text(
                l.csvHelp(layout.racks, layout.lastLevel, '${layout.example}'),
                style: muted,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                minLines: 5,
                maxLines: 10,
                decoration: InputDecoration(hintText: l.pasteHere),
              ),
              const SizedBox(height: 12),
              FilledButton(onPressed: _import, child: Text(l.import_)),
              const SizedBox(height: 24),
              Text(l.backup, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(l.backupHelp, style: muted),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: empty ? null : _saveFile,
                icon: const Icon(Icons.save_alt),
                label: Text(l.saveBackup),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _restore,
                icon: const Icon(Icons.restore),
                label: Text(l.restore),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: empty ? null : _copy,
                icon: const Icon(Icons.copy_outlined),
                label: Text(l.copyCsv),
              ),
              const SizedBox(height: 8),
              if (empty)
                OutlinedButton.icon(
                  onPressed: () => widget.inventory.importRows(
                    parseStockCsv(sampleCsv, RackLayout.standard).rows,
                  ),
                  icon: const Icon(Icons.science_outlined),
                  label: Text(l.loadSample),
                )
              else
                TextButton.icon(
                  onPressed: _deleteAll,
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.deleteAll),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
