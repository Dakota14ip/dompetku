package com.example.dompetku

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Color
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class DompetkuWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val dayName = widgetData.getString("day_name", null) ?: "Hari Ini"
        val todayExpense = widgetData.getString("today_expense", null) ?: "Rp 0"
        val isOverBudget = widgetData.getBoolean("is_overbudget", false)
        val imagePath = widgetData.getString("active_image_path", null) ?: ""

        val backgroundBitmap = if (imagePath.isNotEmpty()) {
            decodeSampledBitmap(imagePath, 600, 600)
        } else {
            null
        }

        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.dompetku_widget)

            if (backgroundBitmap != null) {
                views.setViewVisibility(R.id.widget_bg_image, View.VISIBLE)
                views.setImageViewBitmap(R.id.widget_bg_image, backgroundBitmap)
            } else {
                views.setViewVisibility(R.id.widget_bg_image, View.GONE)
            }

            views.setTextViewText(R.id.widget_day_name, dayName)
            views.setTextViewText(R.id.widget_amount, todayExpense)

            views.setTextColor(
                R.id.widget_amount,
                Color.parseColor(if (isOverBudget) "#FCA5A5" else "#FFFFFF")
            )
            views.setInt(
                R.id.widget_day_name,
                "setBackgroundResource",
                if (isOverBudget) {
                    R.drawable.widget_day_badge_overbudget
                } else {
                    R.drawable.widget_day_badge
                }
            )
            views.setTextColor(
                R.id.widget_day_name,
                Color.parseColor(if (isOverBudget) "#FCA5A5" else "#F0F6FC")
            )
            views.setInt(
                R.id.widget_add_button,
                "setBackgroundResource",
                if (isOverBudget) {
                    R.drawable.widget_add_button_overbudget
                } else {
                    R.drawable.widget_add_button
                }
            )
            views.setTextColor(
                R.id.widget_add_button,
                Color.parseColor(if (isOverBudget) "#FFFFFF" else "#06202C")
            )

            val openAppIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java
            )
            views.setOnClickPendingIntent(R.id.widget_root, openAppIntent)

            val addTransactionIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java,
                Uri.parse("dompetku://add_transaction")
            )
            views.setOnClickPendingIntent(R.id.widget_add_button, addTransactionIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun decodeSampledBitmap(path: String, reqWidth: Int, reqHeight: Int): Bitmap? {
        return try {
            val file = File(path)
            if (!file.exists()) return null

            val options = BitmapFactory.Options().apply {
                inJustDecodeBounds = true
            }
            BitmapFactory.decodeFile(path, options)

            options.inSampleSize = calculateInSampleSize(options, reqWidth, reqHeight)
            options.inJustDecodeBounds = false
            BitmapFactory.decodeFile(path, options)
        } catch (_: Exception) {
            null
        }
    }

    private fun calculateInSampleSize(
        options: BitmapFactory.Options,
        reqWidth: Int,
        reqHeight: Int
    ): Int {
        val height = options.outHeight
        val width = options.outWidth
        var inSampleSize = 1

        if (height > reqHeight || width > reqWidth) {
            val halfHeight = height / 2
            val halfWidth = width / 2
            while ((halfHeight / inSampleSize) >= reqHeight &&
                (halfWidth / inSampleSize) >= reqWidth
            ) {
                inSampleSize *= 2
            }
        }
        return inSampleSize
    }
}
