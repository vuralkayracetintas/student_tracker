import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../app/session_cubit.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class TeacherNavigation extends StatelessWidget {
  const TeacherNavigation({super.key, this.students = false});
  final bool students;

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

    final selected = students ? 1 : 0;
    final session = context.read<SessionCubit>();
    final change = students
        ? session.back
        : () => session.open(StepId.students);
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
                label: item.$2,
                button: true,
                enabled: index < 2 && index != selected,
                selected: index == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: index < 2 && index != selected ? change : null,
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
                      item.$1,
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
