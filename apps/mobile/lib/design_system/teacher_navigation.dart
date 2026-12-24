import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../app/session_cubit.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class TeacherNavigation extends StatelessWidget {
  const TeacherNavigation({
    super.key,
    this.students = false,
    this.calendar = false,
    this.wallet = false,
    this.onAdd,
  });
  final bool students, calendar, wallet;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final items = [
      (Icons.home_outlined, strings.home),
      (Icons.people_outline_rounded, strings.students),
      (Icons.add_rounded, strings.add),
      (Icons.calendar_today_outlined, strings.calendar),
      (Icons.account_balance_wallet_outlined, strings.wallet),
    ];

    final selected = wallet
        ? 4
        : calendar
        ? 3
        : students
        ? 1
        : 0;
    final session = context.read<SessionCubit>();
    void change(int index) {
      switch (index) {
        case 0:
          session.home();
        case 1:
          session.open(StepId.students);
        case 2:
          if (onAdd != null) {
            onAdd!();
          } else {
            session.calendar('new');
          }
        case 3:
          session.calendar();
        case 4:
          session.finance();
      }
    }

    bool available(int index) => switch (index) {
      2 || 3 => session.hasCalendar,
      4 => session.hasFinance,
      _ => true,
    };
    return CapsuleNavigation([
      for (final (index, item) in items.indexed)
        (
          icon: item.$1,
          label: item.$2,
          open: available(index) ? () => change(index) : null,
        ),
    ], selected);
  }
}

typedef Destination = ({IconData icon, String label, VoidCallback? open});

class CapsuleNavigation extends StatelessWidget {
  const CapsuleNavigation(this.items, this.selected, {super.key});
  final List<Destination> items;
  final int selected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      height: 62,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colors.nav,
        borderRadius: BorderRadius.circular(31),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (index, item) in items.indexed)
            Flexible(
              child: Semantics(
                container: true,
                label: item.label,
                button: true,
                enabled: item.open != null && index != selected,
                selected: index == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: index != selected ? item.open : null,
                  child: Container(
                    width: 60,
                    height: 46,
                    decoration: index == selected
                        ? BoxDecoration(
                            color: colors.navInk,
                            borderRadius: BorderRadius.circular(24),
                          )
                        : null,
                    child: Icon(
                      item.icon,
                      size: 23,
                      color: index == selected ? colors.nav : colors.navInk,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
