package com.ardeman.bedug.car

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import com.ardeman.bedug.PrayerScheduleCache
import java.util.Locale

/** Active Ramadan phase or the “next Ramadan” / refresh message. */
class RamadanCarScreen(carContext: CarContext) : Screen(carContext) {
    override fun onGetTemplate(): Template {
        val snapshot = PrayerScheduleCache.load(carContext)
        val pane = Pane.Builder()
        val phase = snapshot.ramadanPhase
        if (phase != null) {
            pane.addRow(
                Row.Builder()
                    .setTitle(phase.title.ifEmpty { snapshot.ramadanTitle ?: snapshot.title })
                    .addText(phase.label.ifEmpty { " " })
                    .build(),
            )
            val remaining = ((phase.targetMillis - System.currentTimeMillis())
                .coerceAtLeast(0L) / 1000L)
            val hours = remaining / 3600
            val minutes = (remaining % 3600) / 60
            val seconds = remaining % 60
            val countdown = if (hours > 0) {
                String.format(Locale.US, "%d:%02d:%02d", hours, minutes, seconds)
            } else {
                String.format(Locale.US, "%02d:%02d", minutes, seconds)
            }
            pane.addRow(
                Row.Builder()
                    .setTitle(countdown)
                    .addText(phase.detail)
                    .build(),
            )
        } else {
            pane.addRow(
                Row.Builder()
                    .setTitle(
                        (snapshot.ramadanMessage ?: snapshot.refresh).ifEmpty { snapshot.refresh },
                    )
                    .build(),
            )
        }
        return PaneTemplate.Builder(pane.build())
            .setTitle((snapshot.ramadanTitle ?: snapshot.title).ifEmpty { snapshot.title })
            .setHeaderAction(Action.BACK)
            .build()
    }
}
