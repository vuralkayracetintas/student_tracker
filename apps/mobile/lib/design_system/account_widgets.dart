import 'package:material_ui/material_ui.dart';

import '../features/dashboard/presentation/dashboard_art.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class AccountLayout extends StatelessWidget {
  const AccountLayout({
    super.key,
    required this.title,
    required this.children,
    this.onBack,
    this.caption,
    this.bottom,
    this.action,
    this.rays,
    this.trailing,
    this.leading,
    this.busy = false,
  });
  final String title;
  final String? caption;
  final Widget? bottom;
  final List<Widget> children;
  final VoidCallback? onBack;

  /// Fills the place of the back button on a first screen.
  final Widget? leading;
  final Widget? action, trailing;
  final Color? rays;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final s = AppLocalizations.of(context);
    return Scaffold(
      bottomNavigationBar: bottom,
      body: SafeArea(
        minimum: const EdgeInsets.only(top: 44, bottom: 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AbsorbPointer(
              absorbing: busy,
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              SizedBox.square(
                                dimension: 48,
                                child: onBack == null
                                    ? leading
                                    : IconButton(
                                        tooltip: s.goBack,
                                        onPressed: onBack,
                                        style: IconButton.styleFrom(
                                          backgroundColor: c.soft,
                                        ),
                                        icon: const Icon(
                                          Icons.chevron_left_rounded,
                                        ),
                                      ),
                              ),
                              Expanded(
                                child: Text(
                                  caption ?? s.appTitle,
                                  textAlign: TextAlign.center,
                                  style: AppType.body(15, 20, c.ink),
                                ),
                              ),
                              SizedBox.square(dimension: 48, child: trailing),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    title,
                                    style: AppType.display(38, 44, c.ink),
                                  ),
                                ),
                              ),
                              InkMark(Mark.rays, rays ?? c.lavender, 24, 25),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: InkMark(Mark.underline, c.accent, 126, 12),
                          ),
                          const SizedBox(height: 24),
                          ...children,
                          if (busy)
                            LinearProgressIndicator(semanticsLabel: s.waiting),
                        ],
                      ),
                    ),
                  ),
                  if (action != null)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                          child: action,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AccountBanner extends StatelessWidget {
  const AccountBanner(
    this.label,
    this.title, {
    super.key,
    this.trailing,
    this.compact = false,
    this.color,
  });
  final Color? color;
  final String label, title;
  final Widget? trailing;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final size = compact ? 96.0 : 124.0;
    return CustomPaint(
      painter: ProgramBackground(
        color != null
            ? color!
            : trailing != null
            ? c.mint
            : compact
            ? c.sun
            : c.lavender,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: compact ? 18 : 30,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppType.body(15, 20, c.cardInk)),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: AppType.display(compact ? 32 : 30, 36, c.cardInk),
                  ),
                  if (!compact) InkMark(Mark.underline, c.cardInk, 110, 12),
                ],
              ),
            ),
            trailing ??
                CustomPaint(
                  size: Size(size, size * 134 / 132),
                  painter: const BookStack(),
                ),
          ],
        ),
      ),
    );
  }
}

class AccountSection extends StatelessWidget {
  const AccountSection(this.title, {super.key});
  final String title;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 18, 0, 14),
      child: Wrap(
        spacing: 14,
        children: [
          Text(title, style: AppType.display(23, 28, c.ink)),
          InkMark(Mark.arrow, c.ink, 38, 28),
        ],
      ),
    );
  }
}

class AccountTile extends StatelessWidget {
  const AccountTile(
    this.title,
    this.subtitle,
    this.icon,
    this.color,
    this.onTap, {
    super.key,
    this.compact = false,
    this.leading,
    this.selected,
    this.switched,
  });

  /// Set when the row turns something on and off.
  final bool? switched;

  /// Set when the row is one of several choices.
  final bool? selected;

  /// Replaces the icon, for example with a student's initials.
  final Widget? leading;
  final String title, subtitle;
  final bool compact;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: c.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.edge),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: compact ? 11 : 18,
            ),
            child: Row(
              children: [
                leading ??
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: color,
                      child: Icon(icon, size: 21, color: c.cardInk),
                    ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppType.body(16, 21, c.ink)),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: AppType.body(14, 19, c.muted, bold: false),
                      ),
                    ],
                  ),
                ),
                if (selected case final selected?)
                  Semantics(
                    selected: selected,
                    child: Icon(
                      selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 22,
                      color: selected ? c.accent : c.muted,
                    ),
                  )
                else if (switched case final on?)
                  // The whole row is the control.
                  Semantics(
                    toggled: on,
                    child: ExcludeSemantics(
                      child: IgnorePointer(
                        child: Switch(value: on, onChanged: (_) {}),
                      ),
                    ),
                  )
                else if (onTap != null)
                  Icon(Icons.chevron_right_rounded, size: 18, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AccountAction extends StatelessWidget {
  const AccountAction(this.label, this.action, {super.key});
  final String label;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 56),
          backgroundColor: c.nav,
          padding: const EdgeInsets.all(14),
        ),
        onPressed: action,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppType.body(17, 22, action == null ? c.muted : c.navInk),
        ),
      ),
    );
  }
}

class AccountChip extends StatelessWidget {
  const AccountChip(
    this.label,
    this.color,
    this.active,
    this.action, {
    super.key,
  });
  final String label;
  final Color color;
  final bool active;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) {
    final ink = AppColors.of(context).cardInk;
    const checkSize = 18.0;
    const gap = 4.0;
    // Reserve the same width so changing selection never reflows the wrap.
    const inset = (checkSize + gap) / 2;
    return Semantics(
      selected: active,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.symmetric(horizontal: active ? 12 : 12 + inset),
          side: active ? BorderSide(color: ink, width: 1.5) : null,
        ),
        onPressed: action,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (active) ...[
              Icon(Icons.check_rounded, size: checkSize, color: ink),
              const SizedBox(width: gap),
            ],
            Flexible(child: Text(label, style: AppType.body(14, 18, ink))),
          ],
        ),
      ),
    );
  }
}
