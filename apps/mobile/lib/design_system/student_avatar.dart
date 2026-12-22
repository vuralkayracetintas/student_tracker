import 'package:material_ui/material_ui.dart';

import 'theme.dart';

class StudentAvatar extends StatelessWidget {
  const StudentAvatar(this.name, this.color, {super.key, this.large = false});
  final String name;
  final Color color;
  final bool large;
  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+'));
    final initials = [words.first, if (words.length > 1) words.last]
        .map(
          (word) => word.characters
              .take(1)
              .toString()
              .replaceAll('i', 'İ')
              .toUpperCase(),
        )
        .join();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: large ? 44 : 20,
        backgroundColor: color,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              initials,
              style: AppType.body(
                large ? 32 : 14,
                large ? 40 : 19,
                AppColors.of(context).cardInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
