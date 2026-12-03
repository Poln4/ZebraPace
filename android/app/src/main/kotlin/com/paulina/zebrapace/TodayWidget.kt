package com.paulina.zebrapace

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.text.NumberFormat
import java.time.LocalDate
import java.time.Instant
import java.time.ZoneId
import java.time.format.DateTimeFormatter

/// Home-screen widget: today's steps against the pacing envelope. Dart
/// builds the snapshot (lib/domain/services/today_widget_snapshot.dart),
/// labels already translated; this only draws it. PacingAlertWorker
/// refreshes the step count in between when pacing alerts are on.
class TodayWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val views = render(context)
        for (id in ids) manager.updateAppWidget(id, views)
    }

    companion object {
        const val CHANNEL = "zebrapace/widget"
        private const val PREFS = "zebrapace_widget"
        private const val KEY = "today_json"

        fun save(context: Context, json: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY, json).apply()
            updateAll(context)
        }

        /// New step total from the background check. Only today's snapshot
        /// is touched, and only the step-based verdicts are recomputed
        /// (Rest/Flare and "no goal yet" stay as Dart set them).
        fun updateSteps(context: Context, steps: Long) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val o = prefs.getString(KEY, null)?.let { runCatching { JSONObject(it) }.getOrNull() } ?: return
            if (o.optString("date") != LocalDate.now().toString()) return
            o.put("steps", steps)
            val status = o.optString("status")
            if (status in setOf("underGoal", "goalReached", "pastCaution")) {
                val goal = o.optInt("goalSteps"); val caution = o.optInt("cautionSteps")
                o.put("status", when {
                    caution > 0 && steps > caution -> "pastCaution"
                    steps >= goal -> "goalReached"
                    else -> "underGoal"
                })
            }
            o.put("updatedAt", Instant.now().toString())
            prefs.edit().putString(KEY, o.toString()).apply()
            updateAll(context)
        }

        private fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, TodayWidget::class.java))
            if (ids.isEmpty()) return
            val views = render(context)
            for (id in ids) manager.updateAppWidget(id, views)
        }

        private fun render(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.widget_today)
            val open = PendingIntent.getActivity(
                context, 0,
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            views.setOnClickPendingIntent(R.id.widget_root, open)
            val json = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY, null)
            val o = json?.let { runCatching { JSONObject(it) }.getOrNull() }
            if (o == null || o.optString("date") != LocalDate.now().toString()) {
                // Nothing for today yet: open the app once to fill it in.
                views.setTextViewText(R.id.widget_title, o?.optJSONObject("labels")?.optString("title") ?: "ZebraPace")
                views.setTextViewText(R.id.widget_steps, "—")
                views.setTextViewText(R.id.widget_unit, "")
                views.setTextViewText(R.id.widget_status, "")
                views.setViewVisibility(R.id.widget_progress, View.GONE)
                views.setTextViewText(R.id.widget_envelope, "")
                return views
            }
            val labels = o.optJSONObject("labels") ?: JSONObject()
            val fmt = NumberFormat.getIntegerInstance()
            val steps = o.optLong("steps"); val goal = o.optInt("goalSteps"); val caution = o.optInt("cautionSteps")
            val status = o.optString("status")
            views.setTextViewText(R.id.widget_title, labels.optString("title"))
            views.setTextViewText(R.id.widget_steps, fmt.format(steps))
            views.setTextViewText(R.id.widget_unit, labels.optString("stepsUnit"))
            views.setTextViewText(R.id.widget_status, labels.optString(status))
            val hasEnvelope = status != "noEnvelope" && goal > 0
            if (hasEnvelope) {
                val max = maxOf(caution, goal) * 11 / 10
                views.setViewVisibility(R.id.widget_progress, View.VISIBLE)
                views.setProgressBar(R.id.widget_progress, max, minOf(steps, max.toLong()).toInt(), false)
                views.setTextViewText(
                    R.id.widget_envelope,
                    "${labels.optString("goal")} ${fmt.format(goal)} · ${labels.optString("caution")} ${fmt.format(caution)}",
                )
            } else {
                views.setViewVisibility(R.id.widget_progress, View.GONE)
                views.setTextViewText(R.id.widget_envelope, "")
            }
            val updated = runCatching {
                Instant.parse(o.optString("updatedAt")).atZone(ZoneId.systemDefault())
                    .format(DateTimeFormatter.ofPattern("HH:mm"))
            }.getOrNull()
            views.setTextViewText(R.id.widget_updated, if (updated != null) "${labels.optString("updated")} $updated" else "")
            return views
        }
    }
}
