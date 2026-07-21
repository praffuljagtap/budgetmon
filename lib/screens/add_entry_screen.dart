import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../main.dart' show isar;
import '../schema.dart';

/// Brand accent — the red used for the selected category and the primary
/// action. Defined here for now; move to a shared theme once one exists.
const Color _accent = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFD2412A),
  darkColor: Color(0xFFE0543D),
);

/// Drops the time component, keeping only the calendar day. Expenses record
/// the day money was spent, not a wall-clock instant.
DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Human-readable labels for each category, in the order shown in the form.
const Map<ExpenseCategory, String> _categoryLabels = {
  ExpenseCategory.groceries: 'Groceries',
  ExpenseCategory.diningOut: 'Dining',
  ExpenseCategory.transport: 'Transport',
  ExpenseCategory.shopping: 'Shopping',
  ExpenseCategory.health: 'Health',
  ExpenseCategory.utilities: 'Utilities',
  ExpenseCategory.subscriptions: 'Subscriptions',
  ExpenseCategory.housing: 'Housing',
  ExpenseCategory.entertainment: 'Entertainment',
  ExpenseCategory.education: 'Education',
  ExpenseCategory.travel: 'Travel',
  ExpenseCategory.savings: 'Savings',
  ExpenseCategory.other: 'Other',
};

/// Modal presented from the center "+" button in the tab bar. Shown as a
/// [CupertinoSheetRoute] that stops short of the top, following the iOS
/// convention for a create flow.
class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key, this.scrollController});

  /// Controller from the sheet route, attached to the body's scroll view so
  /// drag-to-dismiss coordinates with scrolling. Null when shown outside a
  /// sheet (e.g. a full-page route).
  final ScrollController? scrollController;

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  ExpenseCategory _category = ExpenseCategory.other;
  DateTime _date = _dateOnly(DateTime.now());

  /// Currency derived from the device locale, e.g. "USD"/"$" in the US.
  late final NumberFormat _currency = NumberFormat.simpleCurrency(
    locale: Intl.getCurrentLocale(),
  );

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  /// Parsed amount in cents, or null if the field is empty or not a positive
  /// number. Used to both validate and persist.
  int? get _amountCents {
    final value = double.tryParse(_amountController.text.trim());
    if (value == null || value <= 0) return null;
    return (value * 100).round();
  }

  bool get _canSave => _amountCents != null;

  Future<void> _save() async {
    final cents = _amountCents;
    if (cents == null) return;

    final now = DateTime.now();
    final note = _noteController.text.trim();
    final expense = Expense()
      ..amountCents = cents
      ..currencyCode = _currency.currencyName ?? 'USD'
      ..category = _category
      ..note = note.isEmpty ? null : note
      ..occurredAt = _date
      ..source = ExpenseSource.manual
      ..createdAt = now
      ..updatedAt = now;

    await isar.writeTxn(() => isar.expenses.put(expense));

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Add expense'),
        // Match the mockup: a single close affordance rather than Cancel/Save.
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Icon(CupertinoIcons.xmark),
        ),
      ),
      child: SafeArea(
        child: CustomScrollView(
          controller: widget.scrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList.list(
                children: [
                  _FieldLabel('Amount'),
                  const SizedBox(height: 8),
                  _AmountField(
                    controller: _amountController,
                    symbol: _currency.currencySymbol,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 20),

                  _FieldLabel('Merchant / description'),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: _noteController,
                    placeholder: "e.g. Trader Joe's",
                    padding: const EdgeInsets.all(14),
                  ),
                  const SizedBox(height: 20),

                  _FieldLabel('Category'),
                  const SizedBox(height: 8),
                  _CategorySelector(
                    selected: _category,
                    onChanged: (c) => setState(() => _category = c),
                  ),
                  const SizedBox(height: 20),

                  _FieldLabel('Date'),
                  const SizedBox(height: 8),
                  _DateField(
                    date: _date,
                    onChanged: (d) => setState(() => _date = d),
                  ),
                  const SizedBox(height: 28),
                  
                  CupertinoButton(
                    color: _accent,
                    onPressed: _canSave ? _save : null,
                    child: const Text('Add expense'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Small grey caption sitting above each input.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 15,
        color: CupertinoColors.secondaryLabel.resolveFrom(context),
      ),
    );
  }
}

/// Amount input with a leading currency symbol and a decimal number keyboard.
class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.symbol,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String symbol;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      onChanged: onChanged,
      placeholder: '0.00',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      // Digits with at most one decimal point and two decimal places.
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      padding: const EdgeInsets.all(14),
      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
      prefix: Padding(
        padding: const EdgeInsets.only(left: 14),
        child: Text(
          symbol,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// Dropdown-style field showing the chosen category; opens a wheel picker in
/// a sheet, matching the iOS convention and the [_DateField] below.
class _CategorySelector extends StatelessWidget {
  const _CategorySelector({required this.selected, required this.onChanged});

  final ExpenseCategory selected;
  final ValueChanged<ExpenseCategory> onChanged;

  static final List<ExpenseCategory> _order = _categoryLabels.keys.toList();

  Future<void> _pick(BuildContext context) async {
    var index = _order.indexOf(selected);
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 220,
                child: CupertinoPicker(
                  scrollController: FixedExtentScrollController(
                    initialItem: index,
                  ),
                  itemExtent: 36,
                  onSelectedItemChanged: (i) => index = i,
                  children: [
                    for (final category in _order)
                      Center(child: Text(_categoryLabels[category]!)),
                  ],
                ),
              ),
              CupertinoButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
    onChanged(_order[index]);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _categoryLabels[selected]!,
              style: const TextStyle(fontSize: 16),
            ),
            Icon(
              CupertinoIcons.chevron_up_chevron_down,
              size: 18,
              color: CupertinoColors.secondaryLabel.resolveFrom(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tappable row showing the chosen date; opens a wheel date picker in a sheet.
class _DateField extends StatelessWidget {
  const _DateField({required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    var picked = date;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => Container(
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 220,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: date,
                  maximumDate: DateTime.now(),
                  onDateTimeChanged: (d) => picked = _dateOnly(d),
                ),
              ),
              CupertinoButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CupertinoColors.tertiarySystemFill.resolveFrom(context),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          DateFormat.MMMd().format(date),
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
