import 'package:material_ui/material_ui.dart';

import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import 'dashboard_art.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.day, this.teacher});

  final DateTime day;
  final String? teacher;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 8, right: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        teacher == null
                            ? strings.hello
                            : strings.helloTeacher(teacher!),
                        style: AppType.body(19, 24, colors.ink),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkMark(Mark.rays, colors.accent, 22, 21),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
              Semantics(
                label: strings.notifications,
                button: true,
                enabled: false,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: colors.ink,
                      size: 24,
                    ),
                    Positioned(
                      right: -3,
                      top: -3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.pink,
                        ),
                        child: const SizedBox.square(dimension: 10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 16,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.dayTitle,
                    semanticsLabel: strings.dayTitle.replaceAll('\n', ' '),
                    style: AppType.display(48, 52, colors.ink),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.only(left: 7),
                    child: InkMark(Mark.underline, colors.accent, 136, 12),
                  ),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: -0.14,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 110,
                        minHeight: 42,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.sun,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        strings.dayLabel(day),
                        textAlign: TextAlign.center,
                        style: AppType.display(19, 20, colors.cardInk),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  InkMark(Mark.rays, colors.ink, 19, 19),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }
}
