package com.escapecall.escape_call

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import org.json.JSONArray
import java.io.File

/**
 * After reboot / app update, re-reads [fake_call_profiles.json] and re-arms
 * exact alarms so calls still auto-open without waiting for the user to launch the app.
 */
class FakeCallBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (action != Intent.ACTION_BOOT_COMPLETED &&
            action != Intent.ACTION_MY_PACKAGE_REPLACED &&
            action != "android.intent.action.QUICKBOOT_POWERON" &&
            action != "com.htc.intent.action.QUICKBOOT_POWERON"
        ) {
            return
        }

        // path_provider's getApplicationDocumentsDirectory → app_flutter (getDir("flutter")).
        val flutterDir = context.getDir("flutter", Context.MODE_PRIVATE)
        val file = File(flutterDir, PROFILES_FILE)
        if (!file.exists()) return

        try {
            val root = JSONArray(file.readText())
            val now = System.currentTimeMillis()
            for (i in 0 until root.length()) {
                val obj = root.optJSONObject(i) ?: continue
                val profileId = obj.optString("id")
                if (profileId.isEmpty()) continue
                val scheduledIso = obj.optString("scheduledTime")
                if (scheduledIso.isEmpty()) continue
                val whenMillis = parseIsoMillis(scheduledIso) ?: continue
                if (whenMillis <= now) continue

                val notificationId = profileId.hashCode() and 0x7fffffff
                FakeCallAlarmScheduler.schedule(
                    context = context,
                    notificationId = notificationId,
                    triggerAtMillis = whenMillis,
                    profileId = profileId,
                    callerName = obj.optString("callerName"),
                    callerNumber = obj.optString("callerNumber"),
                    callType = obj.optString("callType").ifEmpty { "phone" },
                )
            }
        } catch (_: Exception) {
            // Corrupt or unreadable file — ignore; app cold start will repair.
        }
    }

    /**
     * Parses ISO-8601 timestamps produced by Dart [DateTime.toIso8601String]
     * (e.g. `2026-09-26T12:00:00.000` or with `Z` / offset).
     */
    private fun parseIsoMillis(iso: String): Long? {
        return try {
            // java.time is available on minSdk 23 via desugaring / API 26+.
            java.time.OffsetDateTime.parse(iso).toInstant().toEpochMilli()
        } catch (_: Exception) {
            try {
                java.time.LocalDateTime.parse(iso)
                    .atZone(java.time.ZoneId.systemDefault())
                    .toInstant()
                    .toEpochMilli()
            } catch (_: Exception) {
                null
            }
        }
    }

    companion object {
        const val PROFILES_FILE = "fake_call_profiles.json"
    }
}
