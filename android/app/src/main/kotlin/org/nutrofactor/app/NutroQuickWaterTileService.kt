package org.nutrofactor.app

import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import es.antonborri.home_widget.HomeWidgetPlugin
import java.text.NumberFormat
import java.util.Locale
import kotlin.math.max

/**
 * Android Quick Settings tile enabling instant `+250 ml` hydration logging
 * straight from the notification shade while keeping [NutroHomeWidgetProvider] in sync.
 */
class NutroQuickWaterTileService : TileService() {

    override fun onStartListening() {
        super.onStartListening()
        refreshTileState()
    }

    override fun onClick() {
        super.onClick()
        val data = HomeWidgetPlugin.getData(applicationContext)
        val todayKey = NutroHomeWidgetProvider.todayDateKey()
        val pendingDate = data.getString(NutroHomeWidgetProvider.KEY_PENDING_WATER_DATE, "") ?: ""
        val currentPending = if (pendingDate == todayKey) {
            max(0, data.getInt(NutroHomeWidgetProvider.KEY_PENDING_WATER_ML, 0))
        } else {
            0
        }

        data.edit()
            .putInt(NutroHomeWidgetProvider.KEY_PENDING_WATER_ML, currentPending + 250)
            .putString(NutroHomeWidgetProvider.KEY_PENDING_WATER_DATE, todayKey)
            .apply()

        refreshTileState()
        NutroHomeWidgetProvider.requestRefresh(applicationContext)
    }

    private fun refreshTileState() {
        val tile = qsTile ?: return
        val data = HomeWidgetPlugin.getData(applicationContext)
        val todayKey = NutroHomeWidgetProvider.todayDateKey()
        val savedDate = data.getString(NutroHomeWidgetProvider.KEY_UPDATED_DATE, "") ?: ""
        val pendingDate = data.getString(NutroHomeWidgetProvider.KEY_PENDING_WATER_DATE, "") ?: ""

        val baseWater = if (savedDate == todayKey) {
            max(0, data.getInt(NutroHomeWidgetProvider.KEY_WATER_ML, 0))
        } else {
            0
        }
        val pendingWater = if (pendingDate == todayKey) {
            max(0, data.getInt(NutroHomeWidgetProvider.KEY_PENDING_WATER_ML, 0))
        } else {
            0
        }
        val totalWater = baseWater + pendingWater
        val goalMl = max(1000, data.getInt(NutroHomeWidgetProvider.KEY_WATER_GOAL_ML, 3000))
        val fmt = NumberFormat.getIntegerInstance(Locale.US)

        tile.label = "Nutro +250 ml"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = "${fmt.format(totalWater)} / ${fmt.format(goalMl)} ml"
        }
        tile.state = Tile.STATE_ACTIVE
        tile.updateTile()
    }
}
