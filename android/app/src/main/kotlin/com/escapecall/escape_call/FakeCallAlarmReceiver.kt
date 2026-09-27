package com.escapecall.escape_call

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.PowerManager
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * Fires at the scheduled time: brings [MainActivity] to the foreground and posts
 * a full-screen-intent notification as a fallback (lock screen / restricted BAL).
 */
class FakeCallAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != ACTION_FIRE) return

        val profileId = intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_PROFILE_ID).orEmpty()
        if (profileId.isEmpty()) return

        val callerName =
            intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_CALLER_NAME).orEmpty().ifEmpty {
                "Incoming call"
            }
        val callerNumber =
            intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_CALLER_NUMBER).orEmpty()
        val callType =
            intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_CALL_TYPE).orEmpty().ifEmpty {
                "phone"
            }
        val notificationId = intent.getIntExtra(
            FakeCallAlarmScheduler.EXTRA_NOTIFICATION_ID,
            profileId.hashCode() and 0x7fffffff,
        )

        val wakeLock = (context.getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(
                PowerManager.PARTIAL_WAKE_LOCK,
                "escape_call:incoming_call",
            ).apply {
                setReferenceCounted(false)
                acquire(10_000L)
            }

        try {
            ensureChannel(context)
            val launchIntent =
                buildLaunchIntent(context, profileId, callerName, callerNumber, callType)
            try {
                context.startActivity(launchIntent)
            } catch (_: Exception) {
                // Fall through to full-screen notification.
            }
            postFullScreenNotification(
                context,
                notificationId,
                profileId,
                callerName,
                callerNumber,
                callType,
                launchIntent,
            )
        } finally {
            if (wakeLock.isHeld) wakeLock.release()
        }
    }

    private fun buildLaunchIntent(
        context: Context,
        profileId: String,
        callerName: String,
        callerNumber: String,
        callType: String,
    ): Intent {
        return Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
            putExtra(FakeCallAlarmScheduler.EXTRA_LAUNCH_FAKE_CALL, true)
            putExtra(FakeCallAlarmScheduler.EXTRA_PROFILE_ID, profileId)
            putExtra(FakeCallAlarmScheduler.EXTRA_CALLER_NAME, callerName)
            putExtra(FakeCallAlarmScheduler.EXTRA_CALLER_NUMBER, callerNumber)
            putExtra(FakeCallAlarmScheduler.EXTRA_CALL_TYPE, callType)
        }
    }

    private fun postFullScreenNotification(
        context: Context,
        notificationId: Int,
        profileId: String,
        callerName: String,
        callerNumber: String,
        callType: String,
        launchIntent: Intent,
    ) {
        val contentPi = PendingIntent.getActivity(
            context,
            notificationId,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val fullScreenPi = PendingIntent.getActivity(
            context,
            notificationId + 1_000_000,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val typeLabel = when (callType) {
            "whatsapp" -> "WhatsApp voice call"
            "messenger" -> "Messenger voice call"
            else -> "Incoming call"
        }
        val body = if (callerNumber.isEmpty()) typeLabel else "$typeLabel · $callerNumber"

        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(callerName)
            .setContentText(body)
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(contentPi)
            .setFullScreenIntent(fullScreenPi, true)
            .setTimeoutAfter(60_000L)
            .build()

        try {
            NotificationManagerCompat.from(context).notify(notificationId, notification)
        } catch (_: SecurityException) {
            // Notifications blocked — activity start above is the only path.
        }

        MainActivity.storePendingLaunch(profileId, callerName, callerNumber, callType)
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val existing = manager.getNotificationChannel(CHANNEL_ID)
        if (existing != null) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = CHANNEL_DESCRIPTION
            enableVibration(true)
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    companion object {
        const val ACTION_FIRE = "com.escapecall.escape_call.ACTION_FIRE_FAKE_CALL"
        const val CHANNEL_ID = "fake_incoming_calls"
        const val CHANNEL_NAME = "Incoming fake calls"
        const val CHANNEL_DESCRIPTION =
            "Full-screen alerts that open the fake call screen on schedule."
    }
}
