package com.example.student_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import org.json.JSONObject

private const val DAY = 86_400_000L

// Written by the app (home_board.dart). A hidden name is never part of it.
private class Item(row: JSONObject, startKey: String) {
  val start = row.getLong(startKey)
  val end = row.optLong("end")
  val title: String = row.getString("title")
  val person: String? = if (row.has("person")) row.getString("person") else null
  val text = listOfNotNull(title, person).joinToString(" · ")
}

private class Board(data: JSONObject, val now: Long) {
  val small = data.getBoolean("small")
  val medium = data.getBoolean("medium")
  val expired = now >= data.getLong("until")
  val upcoming = items(data, "lessons", "start").filter { it.end > now }
  val today = upcoming.filter { it.start < tomorrow(now) }
  val tasks = items(data, "tasks", "due")

  companion object {
    fun load(data: SharedPreferences): Board? =
        try {
          data.getString("board", null)?.let { Board(JSONObject(it), System.currentTimeMillis()) }
        } catch (_: Exception) {
          null
        }

    private fun items(data: JSONObject, key: String, startKey: String): List<Item> {
      val rows = data.getJSONArray(key)
      return List(rows.length()) { Item(rows.getJSONObject(it), startKey) }
    }

    private fun tomorrow(now: Long) =
        Calendar.getInstance()
            .apply {
              timeInMillis = now
              set(Calendar.HOUR_OF_DAY, 0)
              set(Calendar.MINUTE, 0)
              set(Calendar.SECOND, 0)
              set(Calendar.MILLISECOND, 0)
              add(Calendar.DAY_OF_MONTH, 1)
            }
            .timeInMillis
  }
}

private fun format(time: Long, pattern: String) =
    SimpleDateFormat(pattern, Locale("tr", "TR")).format(Date(time))

private fun RemoteViews.show(id: Int, text: String?) {
  setViewVisibility(id, if (text == null) View.GONE else View.VISIBLE)
  setTextViewText(id, text ?: "")
}

abstract class LessonWidget(private val layout: Int) : HomeWidgetProvider() {
  final override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val views = RemoteViews(context.packageName, layout)
    val open = Intent(context, MainActivity::class.java)
    views.setOnClickPendingIntent(
        R.id.widget_root,
        PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_IMMUTABLE),
    )
    draw(context, views, widgetData)
    appWidgetManager.updateAppWidget(appWidgetIds, views)
  }

  protected abstract fun draw(context: Context, views: RemoteViews, data: SharedPreferences)
}

class SmallLessonWidget : LessonWidget(R.layout.widget_small) {
  override fun draw(context: Context, views: RemoteViews, data: SharedPreferences) {
    val board = Board.load(data)
    val lesson = board?.upcoming?.firstOrNull()
    val hint =
        when {
          board?.small == false -> R.string.widget_off
          board == null || board.expired -> R.string.widget_open
          lesson == null -> R.string.widget_none
          else -> null
        }
    views.show(R.id.widget_hint, hint?.let(context::getString))
    val shown = lesson.takeIf { hint == null }
    val running = shown != null && shown.start <= board!!.now
    views.show(
        R.id.widget_label,
        shown?.let { context.getString(if (running) R.string.widget_now else R.string.widget_next) },
    )
    views.show(R.id.widget_time, shown?.let { format(it.start, "HH.mm") })
    views.show(R.id.widget_title, shown?.title)
    views.show(R.id.widget_person, shown?.person)
    val left = if (shown == null) 0 else shown.start - board!!.now
    val counts = left in 1..DAY
    views.show(
        R.id.widget_when,
        when {
          shown == null || counts -> null
          running -> context.getString(R.string.widget_ends, format(shown.end, "HH.mm"))
          else -> format(shown.start, "d MMMM EEEE")
        },
    )
    views.setViewVisibility(R.id.widget_left, if (counts) View.VISIBLE else View.GONE)
    views.setChronometerCountDown(R.id.widget_left, true)
    views.setChronometer(
        R.id.widget_left,
        SystemClock.elapsedRealtime() + left,
        context.getString(R.string.widget_left),
        counts,
    )
  }
}

class MediumLessonWidget : LessonWidget(R.layout.widget_medium) {
  private val lessonRows = intArrayOf(R.id.widget_lesson1, R.id.widget_lesson2, R.id.widget_lesson3)
  private val taskRows = intArrayOf(R.id.widget_task1, R.id.widget_task2)

  override fun draw(context: Context, views: RemoteViews, data: SharedPreferences) {
    val board = Board.load(data)
    val hint =
        when {
          board?.medium == false -> R.string.widget_off
          board == null || board.expired -> R.string.widget_open
          else -> null
        }
    views.show(R.id.widget_hint, hint?.let(context::getString))
    val shown = board.takeIf { hint == null }
    views.show(R.id.widget_today, shown?.let { context.getString(R.string.widget_today) })
    lessonRows.forEachIndexed { index, id ->
      val lesson = shown?.today?.getOrNull(index)
      views.show(
          id,
          when {
            lesson != null -> {
              val time =
                  if (lesson.start <= shown.now) context.getString(R.string.widget_now)
                  else format(lesson.start, "HH.mm")
              "$time  ${lesson.text}"
            }
            shown != null && index == 0 -> context.getString(R.string.widget_none_today)
            else -> null
          },
      )
    }
    views.show(
        R.id.widget_tasks,
        shown?.tasks?.firstOrNull()?.let { context.getString(R.string.widget_tasks) },
    )
    // Three lessons leave room for a single task.
    val room = if ((shown?.today?.size ?: 0) > 2) 1 else 2
    taskRows.forEachIndexed { index, id ->
      val task = shown?.tasks?.getOrNull(index)?.takeIf { index < room }
      views.show(id, task?.let { "${format(it.start, "d MMM")}  ${it.text}" })
    }
  }
}
