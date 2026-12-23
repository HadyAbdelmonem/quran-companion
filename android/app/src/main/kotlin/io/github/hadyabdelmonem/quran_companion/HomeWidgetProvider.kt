package io.github.hadyabdelmonem.quran_companion

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

// Home-screen widget (Phase 9, WG-01, §45 v1.1 candidate).
// Renders ONLY local study numbers pushed by Dart into
// SharedPreferences (today's wird, continue-reading page,
// streak). No ayah text — licensed content is still blocked
// (CT-02) and the widget must never show invented text.
// Tapping opens the app. No permission, no network, no location.
class HomeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        manager: AppWidgetManager,
        ids: IntArray,
    ) {
        for (id in ids) {
            manager.updateAppWidget(id, buildViews(context))
        }
    }

    private fun buildViews(context: Context): RemoteViews {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val english = prefs.getBoolean("english", false)
        val done = prefs.getInt("wirdDone", 0)
        val target = prefs.getInt("wirdTarget", 1)
        val unit = prefs.getString("wirdUnit", "pages") ?: "pages"
        val completed = prefs.getBoolean("wirdCompleted", false)
        val lastPage = prefs.getInt("lastPage", -1)
        val streak = prefs.getInt("streak", 0)

        val views = RemoteViews(context.packageName, R.layout.home_widget)
        views.setTextViewText(
            R.id.widget_title,
            if (english) "Quran Companion" else "رفيق القرآن",
        )
        val unitLabel = when {
            english && unit == "ayahs" -> "ayahs"
            english -> "pages"
            unit == "ayahs" -> "آية"
            else -> "صفحة"
        }
        views.setTextViewText(
            R.id.widget_wird,
            when {
                completed && english -> "Today's wird is complete"
                completed -> "أتممت ورد اليوم"
                english -> "Today's wird: $done of $target $unitLabel"
                else -> "ورد اليوم: ${arabicDigits(done)} من " +
                    "${arabicDigits(target)} $unitLabel"
            },
        )
        if (lastPage > 0) {
            views.setViewVisibility(R.id.widget_continue, View.VISIBLE)
            views.setTextViewText(
                R.id.widget_continue,
                if (english) {
                    "Continue reading — page $lastPage"
                } else {
                    "أكمل القراءة — صفحة ${arabicDigits(lastPage)}"
                },
            )
        } else {
            views.setViewVisibility(R.id.widget_continue, View.GONE)
        }
        if (streak > 0) {
            views.setViewVisibility(R.id.widget_streak, View.VISIBLE)
            views.setTextViewText(
                R.id.widget_streak,
                if (english) {
                    "$streak-day streak"
                } else {
                    "سلسلة ${arabicDigits(streak)} يوم"
                },
            )
        } else {
            views.setViewVisibility(R.id.widget_streak, View.GONE)
        }
        val open = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pending = PendingIntent.getActivity(
            context, 0, open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        views.setOnClickPendingIntent(R.id.widget_root, pending)
        return views
    }

    private fun arabicDigits(value: Int): String =
        value.toString().map { c ->
            if (c in '0'..'9') ('٠' + (c - '0')) else c
        }.joinToString("")

    companion object {
        const val PREFS = "home_widget"
    }
}
