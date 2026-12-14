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

/// Modal that collects one or many cartela numbers, one per growing row.
class AddCardDialog extends StatefulWidget {
  const AddCardDialog({super.key});

  /// Pops with the parsed cartela numbers, or null when cancelled.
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
  final List<TextEditingController> _controllers = <TextEditingController>[];
  final List<FocusNode> _focusNodes = <FocusNode>[];
  final List<String?> _errors = <String?>[];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _appendRow();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _focusNodes.isNotEmpty) {
        _focusNodes.first.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final TextEditingController controller in _controllers) {
      controller.dispose();
    }
    for (final FocusNode focusNode in _focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  /// Adds an empty trailing row. The caller owns the surrounding `setState`.
  void _appendRow() {
    _controllers.add(TextEditingController());
    _focusNodes.add(FocusNode());
    _errors.add(null);
  }

  void _handleChanged(int index, String text) {
    final bool clearError = _errors[index] != null;
    final bool appendRow =
        index == _controllers.length - 1 && text.trim().isNotEmpty;

    setState(() {
      if (clearError) {
        _errors[index] = null;
      }
      if (appendRow) {
        _appendRow();
      }
    });

    if (appendRow) {
      _scrollToBottomSoon();
    }
  }

  void _handleSubmitted(int index) {
    if (index < _controllers.length - 1) {
      _focusNodes[index + 1].requestFocus();
      return;
    }
    if (_controllers[index].text.trim().isEmpty) {
      _submit();
    } else {
      setState(_appendRow);
      _focusSoon(index + 1);
    }
  }

  void _removeRow(int index) {
    if (_controllers.length <= 1) {
      return;
    }
    final bool wasFocused = _focusNodes[index].hasFocus;
    final TextEditingController controller = _controllers.removeAt(index);
    final FocusNode focusNode = _focusNodes.removeAt(index);
    _errors.removeAt(index);
    focusNode.dispose();
    controller.dispose();

    setState(() {
      if (_controllers.isNotEmpty && _controllers.last.text.trim().isNotEmpty) {
        _appendRow();
      }
    });

    if (wasFocused && _focusNodes.isNotEmpty) {
      final int target = index > 0 ? index - 1 : 0;
      _focusSoon(target.clamp(0, _focusNodes.length - 1));
    }
  }

  void _submit() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CartelaRowsResult result = parseCartelaRows(
      _controllers.map((TextEditingController controller) => controller.text),
    );

    if (result.values.isEmpty && !result.hasInvalidRows) {
      setState(() {
        for (int i = 0; i < _errors.length; i++) {
          _errors[i] = null;
        }
        if (_errors.isNotEmpty) {
          _errors[0] = l10n.addCardError;
        }
      });
      _focusSoon(0);
      return;
    }

    if (result.hasInvalidRows) {
      setState(() {
        for (int i = 0; i < _errors.length; i++) {
          _errors[i] = result.invalidIndexes.contains(i)
              ? l10n.addCardError
              : null;
        }
      });
      final int firstInvalid = result.invalidIndexes.reduce(
        (int a, int b) => a < b ? a : b,
      );
      _focusSoon(firstInvalid);
      return;
    }

    Navigator.of(context).pop(result.values);
  }

  void _focusSoon(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && index >= 0 && index < _focusNodes.length) {
        _focusNodes[index].requestFocus();
      }
    });
  }

  void _scrollToBottomSoon() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _buildRow(BuildContext context, AppLocalizations l10n, int index) {
    final bool isLast = index == _controllers.length - 1;
    final bool hasText = _controllers[index].text.trim().isNotEmpty;
    final bool showDelete = _controllers.length > 1 && (!isLast || hasText);

    return Padding(
      key: ValueKey<String>('cartela-row-$index'),
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: ValueKey<String>('cartela-input-$index'),
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.text,
        textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
        decoration: InputDecoration(
          labelText: l10n.cartelaRowLabel(index + 1),
          hintText: l10n.addCardHint,
          errorText: _errors[index],
          prefixIcon: const Icon(Icons.library_add_outlined),
          suffixIcon: showDelete
              ? IconButton(
                  key: ValueKey<String>('cartela-remove-$index'),
                  tooltip: l10n.removeCartelaRow,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _removeRow(index),
                )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onChanged: (String text) => _handleChanged(index, text),
        onSubmitted: (_) => _handleSubmitted(index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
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
    final CartelaRowsResult preview = parseCartelaRows(
      _controllers.map((TextEditingController controller) => controller.text),
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 480, maxHeight: maxHeight),
        // Everything lives in one scroll view so the fields and the Add button
        // stay reachable even on very short screens with the keyboard open.
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      l10n.addCardTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (int i = 0; i < _controllers.length; i++)
                _buildRow(context, l10n, i),
              if (preview.enteredCount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    l10n.cartelaSummary(
                      preview.enteredCount,
                      preview.values.length,
                    ),
                    key: const ValueKey<String>('cartela-summary'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Text(
                l10n.addCardHelp,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _submit, child: Text(l10n.add)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
