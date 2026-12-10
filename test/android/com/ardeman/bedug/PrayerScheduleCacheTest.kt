package com.ardeman.bedug

import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.ZoneOffset
import java.util.TimeZone

class PrayerScheduleCacheTest {
    private val zone = ZoneOffset.ofHours(7)
    private val now = 1_700_000_000_000L // fixed millis for determinism

    @Test
    fun `empty cache shows refresh and no next prayer`() {
        val snapshot = PrayerScheduleCache.fromJson(
            JSONObject("""{"refresh":"Open Bedug","title":"Next Prayer","today":"Today"}"""),
            nowMillis = now,
            zone = zone,
        )
        assertNull(snapshot.next)
        assertTrue(snapshot.day.isEmpty())
        assertEquals("Open Bedug", snapshot.refresh)
        assertEquals("Today", snapshot.todayLabel)
        assertNull(snapshot.ramadanPhase)
    }

    @Test
    fun `blank and missing labels fall back to non-empty defaults`() {
        val blank = PrayerScheduleCache.fromJson(
            JSONObject("""{"title":"","today":"","refresh":""}"""),
            nowMillis = now,
            zone = zone,
        )
        assertEquals("Bedug", blank.title)
        assertEquals("Today", blank.todayLabel)
        assertEquals("Bedug", blank.refresh)

        val missing = PrayerScheduleCache.fromJson(JSONObject(), nowMillis = now, zone = zone)
        assertEquals("Bedug", missing.title)
        assertEquals("Today", missing.todayLabel)
        assertEquals("Bedug", missing.refresh)
    }

    @Test
    fun `picks the first future prayer as next and builds the day list`() {
        // Keep the JVM default zone aligned with the civil-day helper under test.
        val previous = TimeZone.getDefault()
        TimeZone.setDefault(TimeZone.getTimeZone(zone))
        try {
            val fajr = now - 3_600_000
            val dhuhr = now + 3_600_000
            val asr = now + 7_200_000
            val data = JSONObject(
                """
                {
                  "title":"Next Prayer",
                  "today":"Today",
                  "refresh":"Open Bedug",
                  "location":"Jakarta",
                  "locale":"en",
                  "earlier":[{"key":"fajr","name":"Fajr","time":$fajr}],
                  "prayers":[
                    {"key":"dhuhr","name":"Dhuhr","time":$dhuhr},
                    {"key":"asr","name":"Asr","time":$asr}
                  ]
                }
                """.trimIndent(),
            )
            val snapshot = PrayerScheduleCache.fromJson(data, nowMillis = now, zone = zone)
            assertEquals("Dhuhr", snapshot.next?.name)
            assertEquals(listOf("Fajr", "Dhuhr", "Asr"), snapshot.day.map { it.name })
            assertEquals("Jakarta", snapshot.location)
            assertTrue(snapshot.countdownText(now)!!.isNotEmpty())
        } finally {
            TimeZone.setDefault(previous)
        }
    }

    @Test
    fun `ramadan phase appears between imsak and iftar`() {
        val imsak = now - 1_000
        val iftar = now + 3_600_000
        val data = JSONObject(
            """
            {
              "title":"Next Prayer",
              "today":"Today",
              "refresh":"Open Bedug",
              "locale":"en",
              "prayers":[],
              "ramadan":{
                "title":"Ramadan",
                "untilImsak":"Until imsak",
                "untilIftar":"Until iftar",
                "imsak":"Imsak",
                "fajr":"Fajr",
                "maghrib":"Maghrib",
                "until":${now + 86_400_000},
                "fasts":[{
                  "title":"Ramadan 1",
                  "since":${imsak - 3_600_000},
                  "imsak":$imsak,
                  "fajr":${imsak + 600_000},
                  "iftar":$iftar
                }]
              }
            }
            """.trimIndent(),
        )
        val snapshot = PrayerScheduleCache.fromJson(data, nowMillis = now, zone = zone)
        assertEquals("Ramadan 1", snapshot.ramadanPhase?.title)
        assertEquals("Until iftar", snapshot.ramadanPhase?.label)
        assertNull(snapshot.ramadanMessage)
    }

    @Test
    fun `outside a fast shows the next Ramadan message`() {
        val data = JSONObject(
            """
            {
              "title":"Next Prayer",
              "refresh":"Open Bedug",
              "locale":"en",
              "prayers":[],
              "ramadan":{
                "title":"Ramadan",
                "untilImsak":"Until imsak",
                "untilIftar":"Until iftar",
                "imsak":"Imsak",
                "fajr":"Fajr",
                "maghrib":"Maghrib",
                "until":${now + 86_400_000},
                "fasts":[],
                "next":"Begins {date}",
                "nextStart":${now + 8_640_000_000}
              }
            }
            """.trimIndent(),
        )
        val snapshot = PrayerScheduleCache.fromJson(data, nowMillis = now, zone = zone)
        assertNull(snapshot.ramadanPhase)
        assertTrue(snapshot.ramadanMessage!!.contains("Begins"))
    }
}
