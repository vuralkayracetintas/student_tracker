import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import '../domain/subscription.dart';
import 'subscription_cubit.dart';

/// D10. Purchases stay closed until the store products exist, so the screen
/// shows the plans and the stored membership without a price.
class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final session = context.read<SessionCubit>();
    return BlocConsumer<SubscriptionCubit, SubscriptionState>(
      listener: (context, state) {
        if (state.failure == Failure.expired ||
            state.failure == Failure.forbidden) {
          session.accessLost(state.failure!);
        }
      },
      builder: (context, state) {
        final ready = !state.loading && state.failure == null;
        final value = state.value;
        String name(Plan plan) => switch (plan) {
          Plan.monthly => s.plusMonthly,
          Plan.yearly => s.plusYearly,
          Plan.gift => s.plusGift,
        };
        return AccountLayout(
          title: s.plusTitle,
          rays: c.sun,
          onBack: session.back,
          action: ready ? AccountAction(s.plusSoon, null) : null,
          children: [
            if (state.failure case final failure?) ...[
              Text(failureText(s, failure)),
              TextButton(
                onPressed: context.read<SubscriptionCubit>().load,
                child: Text(s.retry),
              ),
            ] else if (state.loading)
              LinearProgressIndicator(semanticsLabel: s.waiting)
            else ...[
              AccountBanner(
                s.plusMembership,
                value == null
                    ? s.plusNone
                    : value.active
                    ? name(value.plan)
                    : s.plusEnded,
                compact: true,
              ),
              if (value != null) ...[
                AccountSection(s.plusMine),
                AccountTile(
                  name(value.plan),
                  !value.active
                      ? s.plusEndedOn(value.endsAt)
                      : value.renews
                      ? s.plusRenewsOn(value.endsAt)
                      : s.plusEndsOn(value.endsAt),
                  Icons.workspace_premium_outlined,
                  c.lavender,
                  null,
                  compact: true,
                ),
              ],
              AccountSection(s.plusOptions),
              AccountTile(
                s.plusMonthly,
                s.plusMonthlyInfo,
                Icons.calendar_today_outlined,
                c.sun,
                null,
                compact: true,
              ),
              AccountTile(
                s.plusYearly,
                s.plusYearlyInfo,
                Icons.verified_user_outlined,
                c.mint,
                null,
                compact: true,
              ),
              AccountTile(
                s.plusIncluded,
                s.plusIncludedInfo,
                Icons.star_outline_rounded,
                c.sun,
                null,
                compact: true,
              ),
              AccountTile(
                s.plusRestore,
                s.plusRestoreInfo,
                Icons.history_rounded,
                c.pink,
                null,
                compact: true,
              ),
              const SizedBox(height: 4),
              Text(
                s.plusFree,
                style: AppType.body(14, 20, c.muted, bold: false),
              ),
            ],
          ],
        );
      },
    );
  }
}
