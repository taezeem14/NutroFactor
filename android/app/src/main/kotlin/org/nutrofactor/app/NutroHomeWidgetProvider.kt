package org.nutrofactor.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import kotlin.math.abs
import kotlin.math.max

/**
 * Obsidian-themed Android Home-Screen Widget surfacing remaining calories & P/C/F macros,
 * live native step count, hydration progress bar, and an instant `+250 ml` water tap action.
 */
class NutroHomeWidgetProvider : HomeWidgetProvider() {

    companion object {
        const val KEY_KCAL_REMAINING = "nf_kcal_remaining"
        const val KEY_PROTEIN_REMAINING = "nf_protein_remaining"
        const val KEY_CARBS_REMAINING = "nf_carbs_remaining"
        const val KEY_FAT_REMAINING = "nf_fat_remaining"
        const val KEY_STEPS_TODAY = "nf_steps_today"
        const val KEY_WATER_ML = "nf_water_ml"
        const val KEY_WATER_GOAL_ML = "nf_water_goal_ml"
        const val KEY_UPDATED_DATE = "nf_updated_date_key"
        const val KEY_PENDING_WATER_ML = "nf_pending_water_adds_ml"
        const val KEY_PENDING_WATER_DATE = "nf_pending_water_date"

        fun requestRefresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, NutroHomeWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return
            val updateIntent = Intent(context, NutroHomeWidgetProvider::class.java).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            context.sendBroadcast(updateIntent)
        }

        fun todayDateKey(): String =
            SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val numberFmt = NumberFormat.getIntegerInstance(Locale.US)
        val todayKey = todayDateKey()

        val savedDate = widgetData.getString(KEY_UPDATED_DATE, "") ?: ""
        val kcalRem = widgetData.getInt(KEY_KCAL_REMAINING, 2100)
        val proteinRem = widgetData.getInt(KEY_PROTEIN_REMAINING, 160)
        val carbsRem = widgetData.getInt(KEY_CARBS_REMAINING, 220)
        val fatRem = widgetData.getInt(KEY_FAT_REMAINING, 65)

        val storedWaterMl = if (savedDate == todayKey) widgetData.getInt(KEY_WATER_ML, 0) else 0
        val pendingWaterDate = widgetData.getString(KEY_PENDING_WATER_DATE, "") ?: ""
        val pendingWaterMl = if (pendingWaterDate == todayKey) {
            max(0, widgetData.getInt(KEY_PENDING_WATER_ML, 0))
        } else {
            0
        }
        val waterMl = storedWaterMl + pendingWaterMl
        val waterGoalMl = max(1000, widgetData.getInt(KEY_WATER_GOAL_ML, 3000))

        val storedSteps = if (savedDate == todayKey) widgetData.getInt(KEY_STEPS_TODAY, 0) else 0
        val nativeStepSnap = StepTrackerForegroundService.readTodaySnapshot(context)
        val nativeSteps = if (nativeStepSnap.dateKey == todayKey) nativeStepSnap.steps else 0
        val stepsToday = max(storedSteps, nativeSteps)

        val kcalOver = kcalRem < 0
        val kcalDisplay = numberFmt.format(abs(kcalRem))
        val kcalCaption = if (kcalOver) "kcal over" else "kcal left"

        val proteinText = if (proteinRem >= 0) "P ${proteinRem}g left" else "P +${abs(proteinRem)}g"
        val carbsText = if (carbsRem >= 0) "C ${carbsRem}g left" else "C +${abs(carbsRem)}g"
        val fatText = if (fatRem >= 0) "F ${fatRem}g left" else "F +${abs(fatRem)}g"
        val stepsText = "${numberFmt.format(stepsToday)} steps"
        val waterText = "${numberFmt.format(waterMl)} / ${numberFmt.format(waterGoalMl)} ml"
        val waterPct = ((waterMl * 100.0) / waterGoalMl).toInt().coerceIn(0, 100)

        val openAppIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openAppPending = PendingIntent.getActivity(
            context,
            401,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val addWaterPending = HomeWidgetBackgroundIntent.getBroadcast(
            context,
            Uri.parse("nutrofactor://water/add?ml=250"),
        )

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.nutro_home_widget).apply {
                setTextViewText(R.id.widget_kcal_value, kcalDisplay)
                setTextViewText(R.id.widget_kcal_caption, kcalCaption)
                setTextViewText(R.id.widget_steps_text, stepsText)
                setTextViewText(R.id.widget_protein_text, proteinText)
                setTextViewText(R.id.widget_carbs_text, carbsText)
                setTextViewText(R.id.widget_fat_text, fatText)
                setTextViewText(R.id.widget_water_text, waterText)
                setProgressBar(R.id.widget_water_bar, 100, waterPct, false)

                setOnClickPendingIntent(R.id.widget_root, openAppPending)
                setOnClickPendingIntent(R.id.widget_add_water_btn, addWaterPending)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
