package com.ardeman.bedug.car

import android.content.Intent
import androidx.car.app.Screen
import androidx.car.app.Session

class BedugCarSession : Session() {
    override fun onCreateScreen(intent: Intent): Screen = NextPrayerScreen(carContext)
}
