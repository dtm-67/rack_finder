import '../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../inventory.dart';
import '../models.dart';
import 'common.dart';

Future<void> openPartForm(
  BuildContext context,
  Inventory inventory, {
  Part? part,
}) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => PartForm(inventory, part)),
);

class PartForm extends StatefulWidget {
  const PartForm(this.inventory, this.part, {super.key});

  final Inventory inventory;
  final Part? part;

  @override
  State<PartForm> createState() => _PartFormState();
}

class _Location {
  _Location([StockLine? line])
    : rack = line?.code.rack,
      level = line?.code.level,
      qty = TextEditingController(text: line?.qty.toString() ?? '');

  int? rack;
  String? level;
  final TextEditingController qty;

  void dispose() => qty.dispose();
}

class _PartFormState extends State<PartForm> {
  final _form = GlobalKey<FormState>();
  late final _partNo = TextEditingController(text: widget.part?.partNo);
  late final _name = TextEditingController(text: widget.part?.name);
  late final _brand = TextEditingController(text: widget.part?.brand);
  late final _models = TextEditingController(text: widget.part?.models);
  late final _price = TextEditingController(
    text: widget.part?.price?.toString().replaceFirst(RegExp(r'\.0$'), ''),
  );
  late final List<_Location> _locations = [
    ...?widget.part?.stock.map(_Location.new),
    if (widget.part == null) _Location(),
  ];
  final _removed = <_Location>[];
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_partNo, _name, _brand, _models, _price]) {
      c.dispose();
    }
    for (final l in [..._locations, ..._removed]) {
      l.dispose();
    }
    super.dispose();
  }

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (_saving || !_form.currentState!.validate()) return;
    final stock = [
      for (final l in _locations)
        StockLine(RackCode(l.rack!, l.level!), int.parse(l.qty.text.trim())),
    ];
    // A part with no location would be missing from the CSV backup.
    if (stock.isEmpty) {
      _say(l.needLocation);
      return;
    }
    if ({for (final s in stock) s.code}.length != stock.length) {
      _say(l.sameTwice);
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.inventory.save(
        Part(
          id: widget.part?.id,
          partNo: _partNo.text,
          name: _name.text,
          brand: _brand.text,
          models: _models.text,
          price: double.tryParse(_price.text.trim()),
          stock: stock,
        ),
      );
      if (mounted) Navigator.pop(context);
    } on DuplicatePartNumber {
      if (!mounted) return;
      setState(() => _saving = false);
      _say(l.duplicate);
    }
  }

  Future<void> _delete() async {
    final part = widget.part!;
    final title = AppLocalizations.of(context).deletePartAsk;
    if (!await confirm(context, title, part.name)) return;
    await widget.inventory.delete(part.id!);
    if (mounted) Navigator.pop(context);
  }

  static const _narrow = EdgeInsets.fromLTRB(12, 16, 8, 16);

  Widget _field(
    TextEditingController c,
    String label, {
    String? hint,
    EdgeInsets? padding,
    String? Function(String)? check,
    TextInputType? keyboard,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: c,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        contentPadding: padding,
      ),
      validator: check == null ? null : (v) => check((v ?? '').trim()),
    ),
  );

  Widget _pick<T>(
    String label,
    T? value,
    Set<T> options,
    ValueChanged<T?> set,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      menuMaxHeight: 320,
      decoration: InputDecoration(labelText: label, contentPadding: _narrow),
      items: [
        for (final o in options) DropdownMenuItem(value: o, child: Text('$o')),
      ],
      onChanged: set,
      validator: (v) => v == null ? AppLocalizations.of(context).pickOne : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String? required(String v) => v.isEmpty ? t.required : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.part == null ? t.addPart : t.editPart),
        actions: [
          if (widget.part != null)
            IconButton(
              tooltip: t.deletePart,
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_partNo, t.partNumber, check: required),
              _field(_name, t.name, check: required),
              _field(_brand, t.brandOptional),
              _field(_models, t.modelsOptional, hint: t.commas),
              _field(
                _price,
                t.priceOptional,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                check: (v) => v.isEmpty || (double.tryParse(v) ?? -1) >= 0
                    ? null
                    : t.enterNumber,
              ),
              Text(t.locations, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final l in _locations)
                Row(
                  key: ObjectKey(l),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _pick<int>(
                        t.rack,
                        l.rack,
                        // Keep an older, out of range value visible.
                        {
                          for (
                            var r = 1;
                            r <= widget.inventory.layout.racks;
                            r++
                          )
                            r,
                          ?l.rack,
                        },
                        (v) => l.rack = v,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _pick<String>(t.row, l.level, {
                        ...widget.inventory.layout.levels,
                        ?l.level,
                      }, (v) => l.level = v),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _field(
                        l.qty,
                        t.qtyField,
                        padding: _narrow,
                        keyboard: TextInputType.number,
                        check: (v) =>
                            (int.tryParse(v) ?? -1) >= 0 ? null : t.wholeNumber,
                      ),
                    ),
                    IconButton(
                      tooltip: t.removeLocation,
                      onPressed: () => setState(() {
                        _locations.remove(l);
                        _removed.add(l);
                      }),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              TextButton.icon(
                onPressed: () => setState(() => _locations.add(_Location())),
                icon: const Icon(Icons.add),
                label: Text(t.addLocation),
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: _save, child: Text(t.save)),
            ],
          ),
        ),
      ),
    );
  }
}
