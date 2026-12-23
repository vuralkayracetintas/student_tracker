import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/session_cubit.dart';
import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/session_repository.dart';

String failureText(AppLocalizations s, Failure failure) => switch (failure) {
  Failure.credentials => s.invalidLogin,
  Failure.code => s.invalidCode,
  Failure.invalid => s.badRequest,
  Failure.forbidden => s.denied,
  Failure.notFound => s.serviceError,
  Failure.expired => s.expired,
  Failure.offline => s.offline,
  Failure.limit => s.limited,
  Failure.packageEmpty => s.ddPackageEmpty,
  Failure.durationRequired => s.ddDurationRequired,
  Failure.conflict => s.alreadyExists,
  Failure.storage => s.storageError,
  Failure.unavailable => s.serviceError,
  Failure.localLogout => s.partialLogout,
  Failure.incompleteLogout => s.incompleteLogout,
};

class _SuccessNotice extends StatelessWidget {
  const _SuccessNotice(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.mint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 22,
              color: c.cardInk,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: AppType.body(14, 20, c.cardInk)),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      password = TextEditingController(),
      code = TextEditingController(),
      name = TextEditingController();
  bool hidden = true;

  @override
  void dispose() {
    for (final controller in [email, password, code, name]) {
      controller.dispose();
    }
    super.dispose();
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (form.currentState?.validate() != true) return;
    context.read<SessionCubit>().submit(
      email: email.text.trim(),
      password: password.text,
      code: code.text.trim(),
      name: name.text.trim(),
    );
  }

  Widget field(
    TextEditingController controller,
    String label,
    String? Function(String?) validate, {
    String? hint,
  }) {
    final c = AppColors.of(context);
    final s = AppLocalizations.of(context);
    final secure = controller == password;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        validator: validate,
        autocorrect: false,
        enableSuggestions: false,
        obscureText: secure && hidden,
        keyboardType: controller == email
            ? TextInputType.emailAddress
            : TextInputType.text,
        style: AppType.body(16, 22, c.ink, bold: false),
        decoration: InputDecoration(
          labelText: label,
          helperText: hint,
          helperMaxLines: 4,
          errorMaxLines: 5,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          filled: true,
          fillColor: c.surface,
          contentPadding: const EdgeInsets.fromLTRB(16, 28, 8, 23),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: c.edge),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          suffixIcon: secure
              ? IconButton(
                  tooltip: hidden ? s.showPassword : s.hidePassword,
                  onPressed: () => setState(() => hidden = !hidden),
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                )
              : const Icon(Icons.edit_outlined, size: 18),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context), s = AppLocalizations.of(context);
    final flow = context.watch<SessionCubit>();
    final state = flow.state;
    final step = state.step;
    final error = state.error;
    final feedback = <Widget>[
      if (error != null)
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              step == StepId.verify && error == Failure.code
                  ? s.invalidVerification
                  : failureText(s, error),
              style: AppType.body(15, 21, Theme.of(context).colorScheme.error),
            ),
          ),
        ),
    ];

    if (step == StepId.checking) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: error == null
                  ? CircularProgressIndicator(semanticsLabel: s.waiting)
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ...feedback,
                        AccountAction(s.retry, flow.start),
                        TextButton(
                          onPressed: flow.logout,
                          child: Text(s.signOut),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
    }
    if (step == StepId.invite) {
      return AccountLayout(
        title: s.invite,
        rays: c.mint,
        onBack: flow.back,
        action: AccountAction(s.goBack, flow.back),
        children: [
          Text(s.inviteInfo, style: AppType.body(18, 26, c.ink)),
          const SizedBox(height: 18),
          AccountTile(
            s.signIn,
            s.useEmail,
            Icons.login,
            c.mint,
            () => flow.open(StepId.login),
          ),
          AccountTile(
            s.newAccount,
            s.registeredHint,
            Icons.group_outlined,
            c.lavender,
            () => flow.open(StepId.register),
          ),
        ],
      );
    }
    void login() => flow.open(StepId.login);
    void register() => flow.open(StepId.register);
    void invite() => flow.open(StepId.invite);
    if (step == StepId.welcome) {
      return AccountLayout(
        title: s.welcome,
        action: AccountAction(s.signIn, login),
        children: [
          ...feedback,
          AccountBanner(s.tagline, s.appTitle),
          AccountSection(s.begin),
          AccountTile(
            s.newAccount,
            s.audience,
            Icons.group_outlined,
            c.lavender,
            register,
          ),
          AccountTile(s.haveCode, s.joinHint, Icons.link, c.mint, invite),
          AccountTile(s.member, s.useEmail, Icons.login, c.sun, login),
        ],
      );
    }
    final (title, action) = switch (step) {
      StepId.register => (s.newAccount, s.signUp),
      StepId.verify => (s.verify, s.verifyAction),
      StepId.forgot => (s.forgot, s.sendReset),
      StepId.reset => (s.resetPassword, s.resetPassword),
      StepId.create => (s.createArea, s.areaStart),
      _ => (s.again, s.signIn),
    };
    final tabs = step == StepId.login || step == StepId.register;
    return AccountLayout(
      title: title,
      onBack: flow.back,
      busy: state.busy,
      action: AccountAction(state.busy ? s.waiting : action, submit),
      children: [
        if (state.notice case final notice?)
          _SuccessNotice(notice == Notice.verified ? s.verified : s.changed),
        if (tabs)
          Wrap(
            spacing: 8,
            children: [
              AccountChip(s.signIn, c.lavender, step == StepId.login, login),
              AccountChip(s.signUp, c.mint, step == StepId.register, register),
            ],
          ),
        if (tabs) AccountSection(s.accountDetails),
        ...feedback,
        Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (step == StepId.create)
                field(
                  name,
                  s.areaName,
                  (v) => v!.trim().isEmpty || v.trim().length > 80
                      ? s.invalidName
                      : null,
                ),
              if (step == StepId.verify || step == StepId.reset) ...[
                Text(s.codeHint),
                const SizedBox(height: 14),
                field(
                  code,
                  s.code,
                  (v) => RegExp(r'^[a-f0-9]{32}$').hasMatch(v!.trim())
                      ? null
                      : s.invalidCode,
                ),
              ],
              if (step == StepId.forgot) ...[
                Text(s.resetHint),
                const SizedBox(height: 14),
              ],
              if (tabs || step == StepId.forgot)
                field(
                  email,
                  s.email,
                  (v) =>
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                      ? null
                      : s.invalidEmail,
                ),
              if (tabs || step == StepId.reset || step == StepId.verify)
                field(
                  password,
                  switch (step) {
                    StepId.reset => s.newPassword,
                    StepId.verify => s.registrationPassword,
                    _ => s.password,
                  },
                  (v) =>
                      v!.length < 12 || v.length > 128 ? s.passwordHint : null,
                  hint: step == StepId.login ? null : s.passwordHint,
                ),
            ],
          ),
        ),
        if (step == StepId.login)
          AccountTile(
            s.forgot,
            s.sendReset,
            Icons.key_outlined,
            c.lavender,
            () => flow.open(StepId.forgot),
          ),
        if (step == StepId.register) Text(s.registeredHint),
        if (step == StepId.register || step == StepId.forgot)
          TextButton(
            onPressed: () => flow.open(
              step == StepId.register ? StepId.verify : StepId.reset,
            ),
            child: Text(s.verifyExisting),
          ),
        if (tabs) AccountTile(s.invite, s.haveCode, Icons.link, c.mint, invite),
      ],
    );
  }
}
