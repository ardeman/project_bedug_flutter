package com.ardeman.bedug.car

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.OnClickListener
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import androidx.lifecycle.DefaultLifecycleObserver
import androidx.lifecycle.LifecycleOwner
import com.ardeman.bedug.PrayerScheduleCache
import java.util.Timer
import java.util.TimerTask

/** Glanceable next prayer and countdown; actions open today or Ramadan. */
class NextPrayerScreen(carContext: CarContext) : Screen(carContext) {
    private var timer: Timer? = null

    init {
        lifecycle.addObserver(object : DefaultLifecycleObserver {
            override fun onStart(owner: LifecycleOwner) {
                timer?.cancel()
                timer = Timer().also { clock ->
                    clock.scheduleAtFixedRate(object : TimerTask() {
                        override fun run() {
                            carContext.mainExecutor.execute { invalidate() }
                        }
                    }, 60_000L, 60_000L)
                }
            }

            override fun onStop(owner: LifecycleOwner) {
                timer?.cancel()
                timer = null
            }
        })
    }

    override fun onGetTemplate(): Template {
        val snapshot = PrayerScheduleCache.load(carContext)
        val pane = Pane.Builder()
        val next = snapshot.next
        if (next == null) {
            pane.addRow(
                Row.Builder()
                    .setTitle(snapshot.refresh)
                    .addText(snapshot.location.ifEmpty { " " })
                    .build(),
            )
        } else {
            pane.addRow(
                Row.Builder()
                    .setTitle(next.name)
                    .addText(snapshot.formatTime(next.timeMillis))
                    .build(),
            )
            snapshot.countdownText()?.let { countdown ->
                pane.addRow(Row.Builder().setTitle(countdown).build())
            }
            if (snapshot.location.isNotEmpty()) {
                pane.addRow(Row.Builder().setTitle(snapshot.location).build())
            }
        }
        pane.addAction(
            Action.Builder()
                .setTitle(snapshot.todayLabel)
                .setOnClickListener(
                    OnClickListener {
                        screenManager.push(TodayPrayersScreen(carContext))
                    },
                )
                .build(),
        )
        if (snapshot.ramadanPhase != null || snapshot.ramadanMessage != null) {
            val ramadanActionTitle =
                (snapshot.ramadanTitle ?: snapshot.title).ifEmpty { snapshot.title }
            pane.addAction(
                Action.Builder()
                    .setTitle(ramadanActionTitle)
                    .setOnClickListener(
                        OnClickListener {
                            screenManager.push(RamadanCarScreen(carContext))
                        },
                    )
                    .build(),
            )
        }
        return PaneTemplate.Builder(pane.build())
            .setTitle(snapshot.title)
            .setHeaderAction(Action.APP_ICON)
            .build()
    }
}
