import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/account_widgets.dart';
import '../../../design_system/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/session_repository.dart';
import '../../auth/presentation/auth_page.dart' show failureText;
import 'students_cubit.dart';

class StudentForm extends StatefulWidget {
  const StudentForm(this.state, this.back, {super.key});
  final StudentsState state;
  final VoidCallback back;
  @override
  State<StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<StudentForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _subject = TextEditingController();
  final _grade = TextEditingController();
  final _goal = TextEditingController();

  @override
  void dispose() {
    for (final field in [_name, _subject, _grade, _goal]) {
      field.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    String? optional(String text) => text.trim().isEmpty ? null : text.trim();
    context.read<StudentsCubit>().save((
      fullName: _name.text.trim(),
      subject: _subject.text.trim(),
      grade: optional(_grade.text),
      goal: optional(_goal.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final c = AppColors.of(context);
    final error = widget.state.error;
    Widget field(
      TextEditingController controller,
      String label,
      int limit, {
      bool optional = false,
    }) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          controller: controller,
          readOnly: widget.state.loading,
          maxLength: limit,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: controller == _goal
              ? TextInputAction.done
              : TextInputAction.next,
          onFieldSubmitted: controller == _goal ? (_) => _submit() : null,
          validator: (value) {
            final text = value?.trim() ?? '';
            if (!optional && text.isEmpty) return s.requiredField;
            if (text.length > limit ||
                RegExp(r'\p{Cc}', unicode: true).hasMatch(text)) {
              return s.badRequest;
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: optional ? s.optionalField(label) : label,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            counterText: '',
            errorMaxLines: 3,
            filled: true,
            fillColor: c.surface,
            suffixIcon: const Icon(Icons.edit_outlined, size: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: c.edge),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 22,
            ),
          ),
        ),
      );
    }

    return AccountLayout(
      title: s.newStudent,
      caption: s.teacher,
      onBack: widget.back,
      busy: widget.state.loading,
      action: AccountAction(
        widget.state.loading ? s.waiting : s.saveStudent,
        _submit,
      ),
      children: [
        AccountSection(s.studentDetails),
        Form(
          key: _form,
          child: Column(
            children: [
              field(_name, s.fullName, 120),
              field(_subject, s.subject, 80),
              field(_grade, s.grade, 40, optional: true),
              field(_goal, s.goal, 300, optional: true),
            ],
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error == Failure.conflict
                  ? s.saveConflict
                  : failureText(s, error),
              style: AppType.body(15, 21, Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
