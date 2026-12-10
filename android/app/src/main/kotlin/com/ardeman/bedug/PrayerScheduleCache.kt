package com.ardeman.bedug

import android.content.Context
import android.content.SharedPreferences
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONObject
import java.text.DateFormat
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.util.Date
import java.util.Locale

/**
 * Reads the Flutter-written `prayer_widget` JSON for home-screen widgets and
 * Android Auto. Absolute prayer instants let native hosts advance without
 * running Flutter.
 */
data class PrayerEntry(
    val key: String,
    val name: String,
    val timeMillis: Long,
    val endMillis: Long? = null,
)

data class RamadanPhaseSnapshot(
    val title: String,
    val label: String,
    val detail: String,
    val targetMillis: Long,
    val isSahur: Boolean,
)

data class PrayerScheduleSnapshot(
    val title: String,
    val todayLabel: String,
    val refresh: String,
    val location: String,
    val localeTag: String,
    val next: PrayerEntry?,
    val upcoming: List<PrayerEntry>,
    val day: List<PrayerEntry>,
    val ramadanTitle: String?,
    val ramadanPhase: RamadanPhaseSnapshot?,
    val ramadanMessage: String?,
) {
    val locale: Locale get() = Locale.forLanguageTag(localeTag.ifEmpty { "id" })

    fun formatTime(millis: Long): String =
        DateFormat.getTimeInstance(DateFormat.SHORT, locale).format(Date(millis))

    fun countdownText(nowMillis: Long = System.currentTimeMillis()): String? {
        val next = next ?: return null
        val totalSec = ((next.timeMillis - nowMillis).coerceAtLeast(0L) / 1000L)
        val hours = totalSec / 3600
        val minutes = (totalSec % 3600) / 60
        val seconds = totalSec % 60
        return if (hours > 0) {
            String.format(Locale.US, "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            String.format(Locale.US, "%02d:%02d", minutes, seconds)
        }
    }
}

/** Loads [PrayerScheduleSnapshot] from the Flutter-written `prayer_widget` JSON. */
object PrayerScheduleCache {
    const val KEY = "prayer_widget"

    fun load(context: Context, nowMillis: Long = System.currentTimeMillis()): PrayerScheduleSnapshot =
        load(HomeWidgetPlugin.getData(context), nowMillis)

    fun load(
        prefs: SharedPreferences,
        nowMillis: Long = System.currentTimeMillis(),
    ): PrayerScheduleSnapshot {
        val raw = prefs.getString(KEY, null)
        val data = runCatching {
            if (raw.isNullOrBlank()) JSONObject() else JSONObject(raw)
        }.getOrDefault(JSONObject())
        return fromJson(data, nowMillis)
    }

    fun fromJson(
        data: JSONObject,
        nowMillis: Long = System.currentTimeMillis(),
        zone: ZoneId = ZoneId.systemDefault(),
    ): PrayerScheduleSnapshot {
        val prayers = parsePrayers(data.optJSONArray("prayers"))
        val earlier = parsePrayers(data.optJSONArray("earlier"))
        val upcoming = prayers.filter { it.timeMillis > nowMillis }
        val next = upcoming.firstOrNull()
        val day = dayPrayers(earlier, prayers, next, nowMillis, zone)
        val ramadan = data.optJSONObject("ramadan")
        val locale = Locale.forLanguageTag(data.optString("locale", "id"))
        val phase = ramadanPhase(ramadan, nowMillis, locale)
        val ramadanMessage = when {
            ramadan == null -> null
            phase != null -> null
            else -> ramadanIdleMessage(data, ramadan, locale, nowMillis)
        }
        // Car App Library rejects blank template/row titles; optString(key, default)
        // still returns "" when the key exists empty, so normalize here.
        return PrayerScheduleSnapshot(
            title = data.optString("title").ifEmpty { "Bedug" },
            todayLabel = data.optString("today").ifEmpty { "Today" },
            refresh = data.optString("refresh").ifEmpty { "Bedug" },
            location = data.optString("location"),
            localeTag = data.optString("locale", "id"),
            next = next,
            upcoming = upcoming.take(5),
            day = day,
            ramadanTitle = ramadan?.optString("title")?.takeIf { it.isNotEmpty() },
            ramadanPhase = phase,
            ramadanMessage = ramadanMessage,
        )
    }

    private fun parsePrayers(array: org.json.JSONArray?): List<PrayerEntry> {
        if (array == null) return emptyList()
        return (0 until array.length()).mapNotNull { index ->
            val item = array.optJSONObject(index) ?: return@mapNotNull null
            val name = item.optString("name")
            if (name.isEmpty() || !item.has("time")) return@mapNotNull null
            PrayerEntry(
                key = item.optString("key"),
                name = name,
                timeMillis = item.getLong("time"),
                endMillis = if (item.has("end")) item.optLong("end") else null,
            )
        }
    }

    /** Today's passed prayers plus upcoming ones that share the next prayer's day. */
    private fun dayPrayers(
        earlier: List<PrayerEntry>,
        prayers: List<PrayerEntry>,
        next: PrayerEntry?,
        nowMillis: Long,
        zone: ZoneId,
    ): List<PrayerEntry> {
        val anchor = next?.timeMillis ?: nowMillis
        val day = LocalDate.ofInstant(Instant.ofEpochMilli(anchor), zone)
        return (earlier + prayers)
            .filter {
                LocalDate.ofInstant(Instant.ofEpochMilli(it.timeMillis), zone) == day
            }
            .distinctBy { it.key to it.timeMillis }
            .sortedBy { it.timeMillis }
    }

    private fun ramadanPhase(
        ramadan: JSONObject?,
        nowMillis: Long,
        locale: Locale,
    ): RamadanPhaseSnapshot? {
        if (ramadan == null) return null
        val fasts = ramadan.optJSONArray("fasts") ?: return null
        val timeFormat = DateFormat.getTimeInstance(DateFormat.SHORT, locale)
        fun time(millis: Long) = timeFormat.format(Date(millis))
        for (index in 0 until fasts.length()) {
            val fast = fasts.optJSONObject(index) ?: continue
            val since = fast.optLong("since")
            val imsak = fast.optLong("imsak")
            val iftar = fast.optLong("iftar")
            val fajr = fast.optLong("fajr")
            when {
                nowMillis in since until imsak -> {
                    return RamadanPhaseSnapshot(
                        title = fast.optString("title").ifEmpty {
                            ramadan.optString("title").ifEmpty { "Ramadan" }
                        },
                        label = ramadan.optString("untilImsak").ifEmpty { " " },
                        detail = "${ramadan.optString("imsak")} ${time(imsak)} · " +
                            "${ramadan.optString("fajr")} ${time(fajr)}",
                        targetMillis = imsak,
                        isSahur = true,
                    )
                }
                nowMillis in imsak until iftar -> {
                    return RamadanPhaseSnapshot(
                        title = fast.optString("title").ifEmpty {
                            ramadan.optString("title").ifEmpty { "Ramadan" }
                        },
                        label = ramadan.optString("untilIftar").ifEmpty { " " },
                        detail = "${ramadan.optString("maghrib")} ${time(iftar)}",
                        targetMillis = iftar,
                        isSahur = false,
                    )
                }
            }
        }
        return null
    }

    private fun ramadanIdleMessage(
        data: JSONObject,
        ramadan: JSONObject,
        locale: Locale,
        nowMillis: Long,
    ): String {
        val expired = !ramadan.has("until") || nowMillis >= ramadan.optLong("until")
        val next = ramadan.optString("next")
        if (expired || next.isEmpty()) {
            return data.optString("refresh").ifEmpty { "Bedug" }
        }
        val date = DateFormat.getDateInstance(DateFormat.LONG, locale)
            .format(Date(ramadan.optLong("nextStart")))
        return next.replace("{date}", date)
    }
}
