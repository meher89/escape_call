package com.escapecall.escape_call

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Exact AlarmManager schedules that fire [FakeCallAlarmReceiver], which opens
 * [MainActivity] automatically (not only after a notification tap).
 */
object FakeCallAlarmScheduler {
    const val EXTRA_PROFILE_ID = "profileId"
    const val EXTRA_CALLER_NAME = "callerName"
    const val EXTRA_CALLER_NUMBER = "callerNumber"
    const val EXTRA_LAUNCH_FAKE_CALL = "launchFakeCall"
    const val EXTRA_NOTIFICATION_ID = "notificationId"

    fun schedule(
        context: Context,
        notificationId: Int,
        triggerAtMillis: Long,
        profileId: String,
        callerName: String,
        callerNumber: String,
    ) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = pendingIntent(
            context,
            notificationId,
            profileId,
            callerName,
            callerNumber,
        )

        // Cancel any previous alarm for this id first.
        alarmManager.cancel(pending)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAtMillis,
                pending,
            )
        } else {
            @Suppress("DEPRECATION")
            alarmManager.setExact(AlarmManager.RTC_WAKEUP, triggerAtMillis, pending)
        }
    }

    fun cancel(context: Context, notificationId: Int) {
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = pendingIntent(
            context,
            notificationId,
            profileId = "",
            callerName = "",
            callerNumber = "",
        )
        alarmManager.cancel(pending)
        pending.cancel()
    }

    private fun pendingIntent(
        context: Context,
        notificationId: Int,
        profileId: String,
        callerName: String,
        callerNumber: String,
    ): PendingIntent {
        val intent = Intent(context, FakeCallAlarmReceiver::class.java).apply {
            action = FakeCallAlarmReceiver.ACTION_FIRE
            putExtra(EXTRA_NOTIFICATION_ID, notificationId)
            putExtra(EXTRA_PROFILE_ID, profileId)
            putExtra(EXTRA_CALLER_NAME, callerName)
            putExtra(EXTRA_CALLER_NUMBER, callerNumber)
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getBroadcast(context, notificationId, intent, flags)
    }
}
