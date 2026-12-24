import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';

String monthText(DateTime month) => DateFormat('MMMM yyyy', 'tr').format(month);

/// A period between two arrows. [move] receives -1 or 1.
class PeriodBar extends StatelessWidget {
  const PeriodBar(this.label, this.move, {super.key});
  final String label;
  final ValueChanged<int> move;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: s.ddPrev,
          onPressed: () => move(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppType.body(17, 23, AppColors.of(context).ink),
          ),
        ),
        IconButton(
          tooltip: s.ddNext,
          onPressed: () => move(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// One bar for days 1-7, 8-14, 15-21, 22-28 and 29-31 of [month].
class WeekCard extends StatelessWidget {
  const WeekCard({
    super.key,
    required this.title,
    required this.total,
    required this.month,
    required this.values,
    required this.color,
    required this.short,
    required this.full,
    this.highlight,
  });
  final String title, total;
  final DateTime month;
  final List<int> values;
  final Color color;

  /// The text above a bar, and what a screen reader says instead.
  final String Function(int) short, full;
  final int? highlight;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final weeks = values.take(days > 28 ? 5 : 4).toList();
    final top = weeks.fold(1, (max, v) => v > max ? v : max);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.edge),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppType.body(15, 20, c.ink)),
                  Text(total, style: AppType.display(30, 36, c.ink)),
                ],
              ),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: color,
                  shape: const StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Text(
                    monthText(month),
                    style: AppType.body(14, 18, c.cardInk),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, value) in weeks.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    label: '${s.finWeek(i + 1)}: ${full(value)}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        FittedBox(
                          child: Text(
                            short(value),
                            style: AppType.body(13, 18, c.ink),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 6 + 40 * value / top,
                          decoration: BoxDecoration(
                            color: i == highlight ? color : c.soft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          child: Text(
                            s.finWeek(i + 1),
                            style: AppType.body(13, 18, c.muted, bold: false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
