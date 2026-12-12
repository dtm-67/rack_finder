import '../l10n/app_localizations.dart';

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, this.subtitle, {super.key});

  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A rack code drawn like the label stuck on the shelf edge.
class BinLabel extends StatelessWidget {
  const BinLabel(this.code, {super.key, this.large = false});

  final RackCode code;
  final bool large;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minWidth: large ? 52 : 40),
    padding: EdgeInsets.symmetric(horizontal: 6, vertical: large ? 6 : 2),
    decoration: BoxDecoration(
      color: amber,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      '$code',
      textAlign: TextAlign.center,
      style: TextStyle(
        color: onAmber,
        fontSize: large ? 16 : 12,
        fontWeight: FontWeight.w600,
        fontFeatures: tabular,
      ),
    ),
  );
}

/// Rows of a list inside one card, separated by hairlines.
class Panel extends StatelessWidget {
  const Panel(this.children, {super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String message, {
  String? action,
}) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(action ?? l.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}
