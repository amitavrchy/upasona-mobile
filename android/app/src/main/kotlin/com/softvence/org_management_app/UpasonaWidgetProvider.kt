package com.softvence.org_management_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home-screen widget: the next (or open) upasona with a live countdown, which slots are done
 * today, and the daily mantra. The app writes the data (lib/core/home_widget/home_widget_sync.dart);
 * the phase is worked out here on the device clock, so it stays right while the app is closed.
 */
class UpasonaWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val state = WidgetState.from(widgetData, System.currentTimeMillis())
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, render(context, state))
        }
    }

    private fun render(context: Context, s: WidgetState): RemoteViews =
        RemoteViews(context.packageName, R.layout.upasona_widget).apply {
            setOnClickPendingIntent(
                R.id.widget_root,
                // Opens the app on Today (its home route).
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
            )
            setTextViewText(R.id.widget_title, s.title)
            setTextViewText(R.id.widget_count, s.count)
            setTextViewText(R.id.widget_headline, s.headline)
            setTextViewText(R.id.widget_slots, s.slots)
            if (s.target > 0) {
                // Counts down on its own, without waking the app every second.
                val base = SystemClock.elapsedRealtime() + (s.target - System.currentTimeMillis())
                setChronometer(R.id.widget_countdown, base, null, true)
                setChronometerCountDown(R.id.widget_countdown, true)
                setViewVisibility(R.id.widget_countdown, View.VISIBLE)
            } else {
                setViewVisibility(R.id.widget_countdown, View.GONE)
            }
            setTextViewText(R.id.widget_mantra, s.mantra)
            setViewVisibility(R.id.widget_mantra, if (s.mantra.isBlank()) View.GONE else View.VISIBLE)
        }
}

/** What to draw at [now]. Mirrors upasonaPhase() in lib/features/upasona/upasona_status.dart. */
internal data class WidgetState(
    val title: String,
    val count: String,
    val headline: String,
    val target: Long,
    val slots: String,
    val mantra: String,
) {
    companion object {
        private fun SharedPreferences.str(k: String) = getString(k, null) ?: ""
        private fun SharedPreferences.ms(k: String) = getString(k, null)?.toLongOrNull() ?: 0L
        private fun SharedPreferences.flag(k: String) = try {
            getBoolean(k, false)
        } catch (_: ClassCastException) {
            false
        }

        private class Slot(val label: String, val start: Long, val end: Long, val done: Boolean)

        fun from(p: SharedPreferences, now: Long): WidgetState {
            val slots = listOf(
                Slot(p.str("m_label"), p.ms("m_start"), p.ms("m_end"), p.flag("m_done")),
                Slot(p.str("e_label"), p.ms("e_start"), p.ms("e_end"), p.flag("e_done")),
            )
            val scheduled = slots.filter { it.start > 0 }
            val title = p.str("title").ifBlank { "Upasona" }
            val mantra = listOf(p.str("mantra"), p.str("mantra_meaning")).filter { it.isNotBlank() }.joinToString(" · ")
            val count = if (scheduled.isEmpty()) "" else "${scheduled.count { it.done }}/${scheduled.size}"
            val slotLine = scheduled.joinToString("    ") { (if (it.done) "✓ " else "○ ") + it.label }

            var headline: String
            var target = 0L
            val pending = scheduled.firstOrNull { !it.done && now <= it.end }
            if (pending != null && now < pending.start) {
                headline = "${pending.label} · ${p.str("lbl_starts_in")}"
                target = pending.start
            } else if (pending != null) {
                headline = "${pending.label} · ${p.str("lbl_ends_in")}"
                target = pending.end
            } else {
                headline = when {
                    scheduled.isEmpty() -> p.str("lbl_none")
                    scheduled.all { it.done } -> p.str("lbl_all_done")
                    else -> p.str("lbl_day_over")
                }
                val next = p.ms("next_start")
                // The data is from an earlier day: today's slots are unknown until the app runs.
                if (next in (now + 1)..Long.MAX_VALUE) {
                    headline = "$headline\n${p.str("next_label")} · ${p.str("lbl_starts_in")}"
                    target = next
                }
            }
            return WidgetState(title, count, headline, target, slotLine, mantra)
        }
    }
}
