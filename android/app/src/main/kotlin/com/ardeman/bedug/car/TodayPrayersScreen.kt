package com.ardeman.bedug.car

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.ItemList
import androidx.car.app.model.ListTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template
import com.ardeman.bedug.PrayerEntry
import com.ardeman.bedug.PrayerScheduleCache

/** Today's obligatory prayer times from the shared cache. */
class TodayPrayersScreen(carContext: CarContext) : Screen(carContext) {
    override fun onGetTemplate(): Template {
        val snapshot = PrayerScheduleCache.load(carContext)
        val list = ItemList.Builder()
        val day = snapshot.day
        if (day.isEmpty()) {
            list.addItem(Row.Builder().setTitle(snapshot.refresh).build())
        } else {
            day.forEach { prayer: PrayerEntry ->
                list.addItem(
                    Row.Builder()
                        .setTitle(prayer.name)
                        .addText(snapshot.formatTime(prayer.timeMillis))
                        .build(),
                )
            }
        }
        return ListTemplate.Builder()
            .setTitle(snapshot.todayLabel)
            .setHeaderAction(Action.BACK)
            .setSingleList(list.build())
            .build()
    }
}
