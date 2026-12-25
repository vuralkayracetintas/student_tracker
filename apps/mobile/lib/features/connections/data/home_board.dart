import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../domain/connections.dart';

/// Hands the board to the native widgets. They only draw what is in it.
class DeviceHomeBoard implements HomeBoard {
  static const key = 'board';
  static const group = 'group.com.example.studentTracker';
  static const iosKinds = ['SmallLessonWidget', 'MediumLessonWidget'];
  static const androidWidgets = ['SmallLessonWidget', 'MediumLessonWidget'];

  @override
  Future<void> show(Board? board) async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await HomeWidget.setAppGroupId(group);
    }
    await HomeWidget.saveWidgetData<String>(
      key,
      board == null ? null : encodeBoard(board),
    );
    for (final (index, android) in androidWidgets.indexed) {
      await HomeWidget.updateWidget(
        androidName: android,
        iOSName: iosKinds[index],
      );
    }
    // Planned last, so that a refusal never leaves the old board on screen.
    // iOS plans the same times itself.
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final times = board == null ? <DateTime>[] : boardTimes(board);
    for (final android in androidWidgets) {
      await HomeWidget.scheduleWidgetUpdates(times, androidName: android);
    }
  }
}

/// The moments at which the widget has to look different.
List<DateTime> boardTimes(Board board) {
  final end = board.until;
  return {
    for (final l in board.lessons) ...[
      // From here on the time left replaces the date.
      l.start.subtract(const Duration(days: 1)),
      l.start,
      l.end,
    ],
    for (var i = 0; i < boardDays; i++)
      DateTime(end.year, end.month, end.day - i),
  }.toList()..sort();
}

String encodeBoard(Board board) => jsonEncode({
  'until': board.until.millisecondsSinceEpoch,
  'small': board.small,
  'medium': board.medium,
  'lessons': [
    for (final l in board.lessons)
      {
        'start': l.start.millisecondsSinceEpoch,
        'end': l.end.millisecondsSinceEpoch,
        'title': l.title,
        if (l.person != null) 'person': l.person,
      },
  ],
  'tasks': [
    for (final t in board.tasks)
      {
        'due': t.due.millisecondsSinceEpoch,
        'title': t.title,
        if (t.person != null) 'person': t.person,
      },
  ],
});
