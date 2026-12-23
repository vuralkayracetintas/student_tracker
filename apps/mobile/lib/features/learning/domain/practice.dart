typedef FocusPlan = ({int minutes, int breakMinutes, int goal});

/// Time worked as measured by the server when the answer arrived at [at].
typedef OpenFocus = ({
  String id,
  int minutes,
  Duration spent,
  bool running,
  DateTime at,
  String? homeworkId,
});
typedef FocusEntry = ({
  String id,
  DateTime start,
  int seconds,
  bool completed,
  String? homeworkId,
});
typedef Mistake = ({
  String id,
  String title,
  String text,
  bool solved,
  bool hasImage,
  DateTime date,
  String? homeworkId,
});
typedef PracticeExam = ({
  String id,
  String title,
  DateTime day,
  int correct,
  int wrong,
  int blank,
  int penalty,
});

/// Penalty is the number of wrong answers that cancel one correct answer.
double netScore(int correct, int wrong, int penalty) =>
    penalty == 0 ? correct.toDouble() : correct - wrong / penalty;

enum BadgeKind { firstFocus, tenFocus, tenHours, week, firstExam, tenSolved }

typedef Badge = ({BadgeKind kind, int value, int target});

/// Private to the student. Study time and exam results are never combined.
class Practice {
  const Practice({
    this.plan = (minutes: 25, breakMinutes: 5, goal: 60),
    this.open,
    this.focus = const [],
    this.mistakes = const [],
    this.exams = const [],
  });
  final FocusPlan plan;
  final OpenFocus? open;
  // Oldest first. Only recorded sessions.
  final List<FocusEntry> focus;
  // Newest first.
  final List<Mistake> mistakes;
  final List<PracticeExam> exams;

  static DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);
  static int _minutes(Iterable<FocusEntry> rows) =>
      rows.fold(0, (sum, f) => sum + f.seconds) ~/ 60;

  Iterable<FocusEntry> on(DateTime day) =>
      focus.where((f) => _day(f.start) == _day(day));
  int minutesOn(DateTime day) => _minutes(on(day));
  int minutesFor(String homeworkId) =>
      _minutes(focus.where((f) => f.homeworkId == homeworkId));

  /// The longest run ever, so a missed day never takes a badge away.
  int get longestStreak {
    var best = 0, run = 0;
    DateTime? last;
    for (final day
        in focus.map((f) => _day(f.start)).toSet().toList()..sort()) {
      final next =
          last != null && day == DateTime(last.year, last.month, last.day + 1);
      run = next ? run + 1 : 1;
      if (run > best) best = run;
      last = day;
    }
    return best;
  }

  /// Effort only. Scores never earn a badge.
  List<Badge> get badges {
    final completed = focus.where((f) => f.completed).length;
    return [
      (kind: BadgeKind.firstFocus, value: completed, target: 1),
      (kind: BadgeKind.tenFocus, value: completed, target: 10),
      (kind: BadgeKind.tenHours, value: _minutes(focus) ~/ 60, target: 10),
      (kind: BadgeKind.week, value: longestStreak, target: 7),
      (kind: BadgeKind.firstExam, value: exams.length, target: 1),
      (
        kind: BadgeKind.tenSolved,
        value: mistakes.where((m) => m.solved).length,
        target: 10,
      ),
    ];
  }
}
