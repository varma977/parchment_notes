package com.localhostsoftwares.notes

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONArray
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class TaskeeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    private fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
    ) {
        val data = HomeWidgetPlugin.getData(context)
        val views = RemoteViews(context.packageName, R.layout.task_widget)

        val pendingCount = data.getInt("pending_count", 0)
        val doneCount = data.getInt("done_count", 0)
        val recentJson = data.getString("recent_tasks", "[]") ?: "[]"

        views.setTextViewText(R.id.widget_pending_count, pendingCount.toString())
        views.setTextViewText(R.id.widget_done_count, doneCount.toString())

        val tasks = JSONArray(recentJson)
        val sb = StringBuilder()
        for (i in 0 until tasks.length()) {
            if (i > 0) sb.append("\n")
            sb.append("• ${tasks.getString(i)}")
        }
        views.setTextViewText(
            R.id.widget_task_list,
            if (sb.isEmpty()) "No pending tasks" else sb.toString(),
        )

        val time = SimpleDateFormat("h:mm a", Locale.getDefault()).format(Date())
        views.setTextViewText(R.id.widget_updated_time, time)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}