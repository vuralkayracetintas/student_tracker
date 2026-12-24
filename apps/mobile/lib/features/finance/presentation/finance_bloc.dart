import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../auth/domain/session_repository.dart';
import '../domain/finance.dart';

sealed class FinanceEvent {
  const FinanceEvent();
}

/// Without an id only the overview is read.
class OpenFinance extends FinanceEvent {
  const OpenFinance([this.studentId]);
  final String? studentId;
}

/// Clears a message when the teacher moves to another screen.
class DismissFinance extends FinanceEvent {
  const DismissFinance();
}

class SaveFinance extends FinanceEvent {
  SaveFinance(this.action, this.studentId, this.fields, {this.id})
    : key = const Uuid().v4();
  final FinanceAction action;
  final String studentId, key;
  final Map<String, Object> fields;
  final String? id;
}

class AddExpense extends FinanceEvent {
  const AddExpense(this.expense);
  final Expense expense;
}

class RemoveExpense extends FinanceEvent {
  const RemoveExpense(this.id);
  final String id;
}

class FinanceState {
  const FinanceState({
    this.board,
    this.statement,
    this.expenses,
    this.busy = false,
    this.recheck = false,
    this.saved = false,
    this.failure,
    this.retry,
  });
  final FinanceBoard? board;
  final Statement? statement;
  // Null when this device could not read them. They are not overwritten then.
  final List<Expense>? expenses;
  // recheck: the statement was reloaded because an earlier entry may be stored.
  final bool busy, recheck, saved;
  final Failure? failure;
  final FinanceEvent? retry;
}

class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  FinanceBloc(this.repository, this.store, this.area, {String? studentId})
    : super(const FinanceState()) {
    on<FinanceEvent>(_handle);
    add(OpenFinance(studentId));
  }
  final FinanceRepository repository;
  final ExpenseStore store;
  final String area;
  // The server may have stored this entry although its answer was lost.
  SaveFinance? _unconfirmed;
  // The teacher has seen the stored entries since then.
  bool _seen = false;

  bool _same(SaveFinance a, FinanceEvent? b) =>
      b is SaveFinance &&
      a.action == b.action &&
      a.studentId == b.studentId &&
      a.id == b.id &&
      jsonEncode(a.fields) == jsonEncode(b.fields);

  Future<List<Expense>?> _expenses() async {
    try {
      return state.expenses ?? await store.read(area);
    } catch (_) {
      return null;
    }
  }

  Future<FinanceState> _load(
    String? studentId, {
    bool saved = false,
    bool recheck = false,
  }) async {
    final expenses = await _expenses();
    final board = await repository.board();
    final statement = studentId == null
        ? null
        : await repository.statement(studentId);
    if (_unconfirmed?.studentId == studentId) _seen = true;
    return FinanceState(
      board: board,
      statement: statement,
      expenses: expenses,
      saved: saved,
      recheck: recheck,
      failure: recheck ? Failure.conflict : null,
      retry: recheck ? OpenFinance(studentId) : null,
    );
  }

  Future<void> _handle(FinanceEvent event, Emitter<FinanceState> emit) async {
    if (state.busy) return;
    final before = state;
    if (event is SaveFinance) {
      if (_same(event, before.retry)) {
        event = before.retry! as SaveFinance;
      } else if (_same(event, _unconfirmed)) {
        event = _unconfirmed!;
      }
    }
    FinanceState keep({
      bool busy = false,
      bool saved = false,
      Failure? failure,
      FinanceEvent? retry,
      List<Expense>? expenses,
    }) => FinanceState(
      board: before.board,
      statement: before.statement,
      expenses: expenses ?? before.expenses,
      busy: busy,
      saved: saved,
      failure: failure,
      retry: retry,
    );
    if (event is DismissFinance) {
      emit(keep());
      return;
    }
    if (event is OpenFinance &&
        event.studentId != before.statement?.student.id) {
      // Never show another student's statement while loading.
      emit(
        FinanceState(
          board: before.board,
          expenses: before.expenses,
          busy: true,
        ),
      );
    } else {
      emit(keep(busy: true));
    }
    var stored = false;
    try {
      switch (event) {
        case OpenFinance(:final studentId):
          // Say so when an unanswered entry of this student may be stored.
          emit(
            await _load(
              studentId,
              recheck:
                  studentId != null &&
                  !_seen &&
                  _unconfirmed?.studentId == studentId,
            ),
          );
        case SaveFinance(
          :final action,
          :final studentId,
          :final id,
          :final fields,
          :final key,
        ):
          final adding = action == FinanceAction.addEntry;
          if (adding &&
              _unconfirmed != null &&
              _unconfirmed!.studentId == studentId &&
              _unconfirmed!.key != key) {
            // Edited content gets a new key. Show what is stored first.
            if (!_seen) {
              emit(await _load(studentId, recheck: true));
              return;
            }
            _unconfirmed = null;
          }
          try {
            await repository.save(action, id, fields, key);
          } catch (e) {
            if (adding &&
                (e is! Failure ||
                    e == Failure.offline ||
                    e == Failure.unavailable)) {
              _unconfirmed = event;
              _seen = false;
            }
            rethrow;
          }
          stored = true;
          if (_unconfirmed?.key == key) _unconfirmed = null;
          emit(await _load(studentId, saved: true));
        case AddExpense(:final expense):
          // Read the device again so that another write is not lost.
          final items = [
            ...(await store.read(area)).where((e) => e.id != expense.id),
            expense,
          ]..sort((a, b) => b.day.compareTo(a.day));
          await store.write(area, items);
          emit(keep(expenses: items, saved: true));
        case RemoveExpense(:final id):
          final items = (await store.read(area))
              .where((e) => e.id != id)
              .toList();
          await store.write(area, items);
          emit(keep(expenses: items, saved: true));
        case DismissFinance():
      }
    } catch (e) {
      final local = event is AddExpense || event is RemoveExpense;
      final failure = e is Failure
          ? e
          : local
          ? Failure.storage
          : Failure.unavailable;
      final denied = failure == Failure.expired || failure == Failure.forbidden;
      final reload =
          stored || failure == Failure.conflict || failure == Failure.notFound;
      final studentId = switch (event) {
        SaveFinance(:final studentId) => studentId,
        OpenFinance(:final studentId) => studentId,
        _ => null,
      };
      final hide = denied || stored || event is OpenFinance;
      emit(
        FinanceState(
          board: hide ? null : before.board,
          statement: hide ? null : before.statement,
          expenses: before.expenses,
          // The entry is stored, only the refresh failed. Leave the form.
          saved: stored,
          failure: failure,
          retry: reload ? OpenFinance(studentId) : event,
        ),
      );
    }
  }
}
