import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import 'package:isar/isar.dart';

import '../main.dart' show isar;
import '../schema.dart';

/// Brand accent — the red used for the primary action. Mirrors the constant in
/// the add-entry screen; move to a shared theme once one exists.
const Color _accent = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFD2412A),
  darkColor: Color(0xFFE0543D),
);

/// How many expenses the section shows. The full list lives behind "See all".
const int _recentCount = 5;

/// Human-readable labels for each category, shown in each row's subtitle.
const Map<ExpenseCategory, String> _categoryLabels = {
  ExpenseCategory.groceries: 'Groceries',
  ExpenseCategory.diningOut: 'Dining',
  ExpenseCategory.transport: 'Transport',
  ExpenseCategory.housing: 'Housing',
  ExpenseCategory.utilities: 'Utilities',
  ExpenseCategory.subscriptions: 'Subscriptions',
  ExpenseCategory.health: 'Health',
  ExpenseCategory.shopping: 'Shopping',
  ExpenseCategory.entertainment: 'Entertainment',
  ExpenseCategory.education: 'Education',
  ExpenseCategory.travel: 'Travel',
  ExpenseCategory.savings: 'Savings',
  ExpenseCategory.other: 'Other',
};

/// Colour of the small swatch beside each row. The most recent entry is
/// accented; the rest sit in a neutral grey, matching the mockup.
Color _swatchColor(BuildContext context, {required bool highlighted}) {
  return highlighted
      ? CupertinoDynamicColor.resolve(_accent, context)
      : CupertinoColors.systemGrey2.resolveFrom(context);
}

/// The "Recent activity" block on the home screen: a header with a "See all"
/// action and the five most recent expenses, sourced live from Isar.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({super.key, this.onSeeAll});

  /// Invoked when the user taps "See all". Null hides the action.
  final VoidCallback? onSeeAll;

  /// Live stream of the most recent non-deleted expenses, newest first.
  /// `fireImmediately` gives the [StreamBuilder] a first frame without waiting
  /// for the next write.
  Stream<List<Expense>> _recentExpenses() {
    return isar.expenses
        .filter()
        .deletedEqualTo(false)
        .sortByOccurredAtDesc()
        .limit(_recentCount)
        .watch(fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(onSeeAll: onSeeAll),
        StreamBuilder<List<Expense>>(
          stream: _recentExpenses(),
          builder: (context, snapshot) {
            final expenses = snapshot.data;
            if (expenses == null) {
              // First frame before the query resolves — reserve space quietly.
              return const SizedBox(height: 80);
            }
            if (expenses.isEmpty) {
              return const _EmptyState();
            }
            return Column(
              children: [
                for (var i = 0; i < expenses.length; i++)
                  _ActivityRow(
                    expense: expenses[i],
                    highlighted: i == 0,
                    showDivider: i != expenses.length - 1,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// "RECENT ACTIVITY" caption with a trailing "See all" link.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({this.onSeeAll});

  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'RECENT ACTIVITY',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          ),
          if (onSeeAll != null)
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: onSeeAll,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'See all',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: CupertinoDynamicColor.resolve(_accent, context),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Icon(
                    CupertinoIcons.arrow_right,
                    size: 15,
                    color: CupertinoDynamicColor.resolve(_accent, context),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A single expense row: colour swatch, merchant + "Category · Date" subtitle,
/// and the formatted amount on the trailing edge.
class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.expense,
    required this.highlighted,
    required this.showDivider,
  });

  final Expense expense;
  final bool highlighted;
  final bool showDivider;

  /// Merchant is the ideal title; fall back to the note, then the category
  /// label, so a row is never blank.
  String get _title {
    final merchant = expense.merchant?.trim();
    if (merchant != null && merchant.isNotEmpty) return merchant;
    final note = expense.note?.trim();
    if (note != null && note.isNotEmpty) return note;
    return _categoryLabels[expense.category] ?? 'Expense';
  }

  @override
  Widget build(BuildContext context) {
    // Format money in the entry's own currency, honouring the device locale.
    final currency = NumberFormat.simpleCurrency(
      locale: Intl.getCurrentLocale(),
      name: expense.currencyCode,
    );
    final amount = currency.format(expense.amountCents / 100);
    final subtitle =
        '${_categoryLabels[expense.category]} · ${DateFormat.MMMd().format(expense.occurredAt)}';

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: showDivider
              ? BorderSide(
                  color: CupertinoColors.separator.resolveFrom(context),
                  width: 0.5,
                )
              : BorderSide.none,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: _swatchColor(context, highlighted: highlighted),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.label.resolveFrom(context),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    color: CupertinoColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            amount,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: CupertinoColors.label.resolveFrom(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when no expenses exist yet, so the section never renders as a blank
/// gap under its header.
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Text(
        'No expenses yet. Add one with the + button.',
        style: TextStyle(
          fontSize: 15,
          color: CupertinoColors.secondaryLabel.resolveFrom(context),
        ),
      ),
    );
  }
}
