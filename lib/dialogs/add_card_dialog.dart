/// "Add Bingo Card(s)" modal for picking pre-generated cartela numbers.
library;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Parses free-form cartela input: single numbers, comma/plain lists and
/// inclusive ranges (`5`, `3-9`, `12, 15, 20-24`).
///
/// Returns the sorted de-duplicated values, and `null` when the whole input
/// is unparseable so the caller can surface the proper error.
List<int>? parseCartelaInput(String input) {
  final Set<int> values = <int>{};
  final RegExp rangePattern = RegExp(r'^(\d+)\s*[-–]\s*(\d+)$');
  final RegExp valuePattern = RegExp(r'^\d+$');
  bool sawAnything = false;
  bool sawBadPart = false;

  for (final String part in input.split(RegExp(r'[\s,;]+'))) {
    if (part.isEmpty) {
      continue;
    }
    sawAnything = true;
    final String trimmed = part.trim();
    final RegExpMatch? range = rangePattern.firstMatch(trimmed);
    if (range != null) {
      final int low = int.parse(range.group(1)!);
      final int high = int.parse(range.group(2)!);
      if (low <= 0 || high > _maxCartelaNo) {
        sawBadPart = true;
        continue;
      }
      if (low <= high) {
        values.addAll(<int>[for (int n = low; n <= high; n++) n]);
      } else {
        sawBadPart = true;
      }
      continue;
    }
    if (valuePattern.hasMatch(trimmed)) {
      final int value = int.parse(trimmed);
      if (value <= 0 || value > _maxCartelaNo) {
        sawBadPart = true;
        continue;
      }
      values.add(value);
      continue;
    }
    sawBadPart = true;
  }

  if (!sawAnything || sawBadPart || values.isEmpty) {
    return null;
  }
  return values.toList(growable: false)..sort();
}

/// Pre-generated library is always 1..20000; bounds-checked here so typos
/// never silently widen the add dialog.
const int _maxCartelaNo = 20000;

/// Outcome of parsing one cartela per form row.
class CartelaRowsResult {
  const CartelaRowsResult({
    required this.values,
    required this.invalidIndexes,
    required this.enteredCount,
  });

  /// Sorted, de-duplicated cartela numbers from all valid rows.
  final List<int> values;

  /// Zero-based row indexes whose non-empty text could not be parsed.
  final Set<int> invalidIndexes;

  /// Number of rows that contain any text, valid or not.
  final int enteredCount;

  bool get hasInvalidRows => invalidIndexes.isNotEmpty;
}

/// Parses a list of per-row inputs, ignoring blank rows and merging duplicates.
CartelaRowsResult parseCartelaRows(Iterable<String> rows) {
  final Set<int> values = <int>{};
  final Set<int> invalidIndexes = <int>{};
  int enteredCount = 0;
  int index = 0;

  for (final String row in rows) {
    final String trimmed = row.trim();
    if (trimmed.isEmpty) {
      index++;
      continue;
    }
    enteredCount++;
    final List<int>? parsed = parseCartelaInput(trimmed);
    if (parsed == null) {
      invalidIndexes.add(index);
    } else {
      values.addAll(parsed);
    }
    index++;
  }

  final List<int> sorted = values.toList(growable: false)..sort();
  return CartelaRowsResult(
    values: sorted,
    invalidIndexes: invalidIndexes,
    enteredCount: enteredCount,
  );
}

/// Modal that collects one or many cartela numbers from a single input field.
class AddCardDialog extends StatefulWidget {
  const AddCardDialog({super.key});

  /// Pops with the collected cartela numbers, or null when cancelled.
  static Future<List<int>?> show(BuildContext context) {
    return showDialog<List<int>>(
      context: context,
      builder: (_) => const AddCardDialog(),
    );
  }

  @override
  State<AddCardDialog> createState() => _AddCardDialogState();
}

class _AddCardDialogState extends State<AddCardDialog> {
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final Set<int> _selected = <int>{};
  String? _inputError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<int> get _sortedSelected => _selected.toList(growable: false)..sort();

  void _handleChanged(String _) {
    if (_inputError != null) {
      setState(() => _inputError = null);
    }
  }

  void _addFromInput() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String input = _inputController.text.trim();
    if (input.isEmpty) {
      setState(() => _inputError = l10n.addCardError);
      _focusNode.requestFocus();
      return;
    }
    final List<int>? parsed = parseCartelaInput(input);
    if (parsed == null) {
      setState(() => _inputError = l10n.addCardError);
      _focusNode.requestFocus();
      return;
    }
    setState(() {
      _selected.addAll(parsed);
      _inputError = null;
    });
    _inputController.clear();
    _focusNode.requestFocus();
  }

  void _finish() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String input = _inputController.text.trim();
    if (input.isNotEmpty) {
      final List<int>? parsed = parseCartelaInput(input);
      if (parsed == null) {
        setState(() => _inputError = l10n.addCardError);
        _focusNode.requestFocus();
        return;
      }
      _selected.addAll(parsed);
    }
    if (_selected.isEmpty) {
      setState(() => _inputError = l10n.addCardError);
      _focusNode.requestFocus();
      return;
    }
    Navigator.of(context).pop(_sortedSelected);
  }

  Widget _buildSelectedList(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final List<int> values = _sortedSelected;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: values.isEmpty
          ? const SizedBox.shrink()
          : Padding(
              key: const ValueKey<String>('cartela-list'),
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(
                    alpha: isDark ? 0.24 : 0.42,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: scheme.primary.withValues(alpha: 0.22),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.cartelaCount(values.length),
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 96),
                      child: SingleChildScrollView(
                        child: Text(
                          values.join(', '),
                          key: const ValueKey<String>('cartela-list-values'),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MediaQueryData media = MediaQuery.of(context);
    // [Dialog] already adds `viewInsets` (the keyboard) to `insetPadding`, so
    // only reserve room for the remaining space above the keyboard here.
    final double maxHeight =
        (media.size.height -
                media.viewInsets.bottom -
                media.padding.top -
                media.padding.bottom -
                48)
            .clamp(120.0, 640.0)
            .toDouble();

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.addCardTitle,
                      textAlign: TextAlign.left,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('cartela-close-button'),
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: const ValueKey<String>('cartela-input'),
                      controller: _inputController,
                      focusNode: _focusNode,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.addCardLabel,
                        hintText: l10n.addCardHint,
                        errorText: _inputError,
                        prefixIcon: const Icon(Icons.library_add_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onChanged: _handleChanged,
                      onSubmitted: (_) => _addFromInput(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 56,
                    child: FilledButton.tonalIcon(
                      key: const ValueKey<String>('cartela-add-button'),
                      onPressed: _addFromInput,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.add),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              _buildSelectedList(context, l10n, Theme.of(context).colorScheme),
              const SizedBox(height: 10),
              Text(
                l10n.addCardHelp,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    key: const ValueKey<String>('cartela-cancel-button'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const ValueKey<String>('cartela-finish-button'),
                    onPressed: _finish,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: Text(l10n.finish),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
