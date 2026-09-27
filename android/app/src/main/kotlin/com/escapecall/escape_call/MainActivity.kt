package com.escapecall.escape_call

import android.app.Activity
import android.app.NotificationManager
import android.content.ContentUris
import android.content.Context
import android.content.Intent
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.ContactsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID

class MainActivity : FlutterActivity() {
    private val permissionsChannel = "com.escapecall.escape_call/permissions"
    private val contactsChannel = "com.escapecall.escape_call/contacts"
    private val ringtonesChannel = "com.escapecall.escape_call/ringtones"
    private val incomingCallChannelName = "com.escapecall.escape_call/incoming_call"

    private var pendingContactResult: MethodChannel.Result? = null
    private var pendingRingtoneResult: MethodChannel.Result? = null
    private var incomingCallChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        }
        super.onCreate(savedInstanceState)
        captureLaunchExtras(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureLaunchExtras(intent)
        flushPendingLaunchToFlutter()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, permissionsChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "canUseFullScreenIntent" -> result.success(canUseFullScreenIntent())
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, contactsChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickContact" -> launchContactPicker(result)
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ringtonesChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "listRingtones" -> result.success(listDeviceRingtones())
                    "pickRingtone" -> launchRingtonePicker(result)
                    "copyRingtoneUri" -> {
                        val uri = call.argument<String>("uri")
                        if (uri.isNullOrBlank()) {
                            result.error("bad_args", "uri is required", null)
                        } else {
                            result.success(copyRingtoneUri(uri))
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        incomingCallChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, incomingCallChannelName)
        incomingCallChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "schedule" -> {
                    val profileId = call.argument<String>("profileId")
                    val whenMillis = call.argument<Number>("whenMillis")?.toLong()
                    val notificationId = call.argument<Number>("notificationId")?.toInt()
                    if (profileId.isNullOrBlank() || whenMillis == null || notificationId == null) {
                        result.error("bad_args", "profileId, whenMillis, notificationId required", null)
                        return@setMethodCallHandler
                    }
                    FakeCallAlarmScheduler.schedule(
                        context = this,
                        notificationId = notificationId,
                        triggerAtMillis = whenMillis,
                        profileId = profileId,
                        callerName = call.argument<String>("callerName").orEmpty(),
                        callerNumber = call.argument<String>("callerNumber").orEmpty(),
                        callType = call.argument<String>("callType").orEmpty().ifEmpty { "phone" },
                    )
                    result.success(null)
                }
                "cancel" -> {
                    val notificationId = call.argument<Number>("notificationId")?.toInt()
                    if (notificationId == null) {
                        result.error("bad_args", "notificationId required", null)
                        return@setMethodCallHandler
                    }
                    FakeCallAlarmScheduler.cancel(this, notificationId)
                    result.success(null)
                }
                "takePendingLaunch" -> {
                    result.success(takePendingLaunch())
                }
                else -> result.notImplemented()
            }
        }

        // Activity may already hold launch extras from a cold start / FSI.
        flushPendingLaunchToFlutter()
    }

    private fun captureLaunchExtras(intent: Intent?) {
        if (intent == null) return
        val launch = intent.getBooleanExtra(FakeCallAlarmScheduler.EXTRA_LAUNCH_FAKE_CALL, false)
        if (!launch) return
        val profileId = intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_PROFILE_ID).orEmpty()
        if (profileId.isEmpty()) return
        storePendingLaunch(
            profileId,
            intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_CALLER_NAME).orEmpty(),
            intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_CALLER_NUMBER).orEmpty(),
            intent.getStringExtra(FakeCallAlarmScheduler.EXTRA_CALL_TYPE).orEmpty().ifEmpty { "phone" },
        )
        // Consume so recreation does not re-open endlessly.
        intent.removeExtra(FakeCallAlarmScheduler.EXTRA_LAUNCH_FAKE_CALL)
    }

    private fun flushPendingLaunchToFlutter() {
        val pending = pendingLaunch ?: return
        val channel = incomingCallChannel ?: return
        // Do not clear here — Dart also reads via takePendingLaunch in case the
        // method handler was not registered yet when this fire-and-forget ran.
        channel.invokeMethod("onIncomingCall", pending)
    }

    private fun listDeviceRingtones(): List<Map<String, String>> {
        val manager = RingtoneManager(this).apply {
            setType(RingtoneManager.TYPE_RINGTONE)
        }
        val cursor = manager.cursor ?: return emptyList()
        val items = mutableListOf<Map<String, String>>()
        var index = 0
        while (cursor.moveToNext() && index < 80) {
            val title = cursor.getString(RingtoneManager.TITLE_COLUMN_INDEX) ?: "Ringtone"
            val uri = manager.getRingtoneUri(index)?.toString() ?: continue
            items += mapOf("title" to title, "uri" to uri)
            index++
        }
        return items
    }

    private fun launchRingtonePicker(result: MethodChannel.Result) {
        if (pendingRingtoneResult != null) {
            pendingRingtoneResult?.error(
                "multiple_requests",
                "Another ringtone pick is already in progress.",
                null,
            )
            pendingRingtoneResult = null
        }
        pendingRingtoneResult = result
        val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
            putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_RINGTONE)
            putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, "Choose ringtone")
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
            putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
        }
        @Suppress("DEPRECATION")
        startActivityForResult(intent, REQUEST_PICK_RINGTONE)
    }

    private fun copyRingtoneUri(uriString: String): String? {
        return try {
            val uri = Uri.parse(uriString)
            val dir = File(filesDir, "ringtones").apply { mkdirs() }
            val outFile = File(dir, "ringtone_${UUID.randomUUID()}.audio")
            contentResolver.openInputStream(uri)?.use { input ->
                FileOutputStream(outFile).use { output -> input.copyTo(output) }
            } ?: return null
            if (outFile.length() == 0L) {
                outFile.delete()
                null
            } else {
                outFile.absolutePath
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun launchContactPicker(result: MethodChannel.Result) {
        if (pendingContactResult != null) {
            pendingContactResult?.error(
                "multiple_requests",
                "Another contact pick is already in progress.",
                null,
            )
            pendingContactResult = null
        }
        pendingContactResult = result
        try {
            val intent = Intent(Intent.ACTION_PICK).apply {
                type = ContactsContract.CommonDataKinds.Phone.CONTENT_TYPE
            }
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_PICK_CONTACT)
        } catch (e: Exception) {
            pendingContactResult?.error("intent_error", e.message, null)
            pendingContactResult = null
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        when (requestCode) {
            REQUEST_PICK_CONTACT -> {
                val result = pendingContactResult
                pendingContactResult = null
                if (result == null) return
                if (resultCode != Activity.RESULT_OK || data?.data == null) {
                    result.success(null)
                    return
                }
                try {
                    result.success(readPickedContact(data.data!!))
                } catch (e: Exception) {
                    result.error("contact_picker_error", e.message, null)
                }
            }
            REQUEST_PICK_RINGTONE -> {
                val result = pendingRingtoneResult
                pendingRingtoneResult = null
                if (result == null) return
                if (resultCode != Activity.RESULT_OK) {
                    result.success(null)
                    return
                }
                @Suppress("DEPRECATION")
                val uri = data?.getParcelableExtra<Uri>(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
                if (uri == null) {
                    result.success(null)
                    return
                }
                val title = RingtoneManager.getRingtone(this, uri)?.getTitle(this) ?: "Device ringtone"
                val localPath = copyRingtoneUri(uri.toString())
                result.success(
                    mapOf(
                        "title" to title,
                        "uri" to uri.toString(),
                        "path" to localPath,
                    ),
                )
            }
            else -> {
                @Suppress("DEPRECATION")
                super.onActivityResult(requestCode, resultCode, data)
            }
        }
    }

    private fun readPickedContact(contactUri: Uri): Map<String, Any?> {
        val projection = arrayOf(
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
            ContactsContract.CommonDataKinds.Phone.NUMBER,
            ContactsContract.CommonDataKinds.Phone.CONTACT_ID,
            ContactsContract.CommonDataKinds.Phone.PHOTO_URI,
            ContactsContract.CommonDataKinds.Phone.PHOTO_THUMBNAIL_URI,
        )

        contentResolver.query(contactUri, projection, null, null, null)?.use { cursor ->
            if (!cursor.moveToFirst()) return emptyMap()

            fun col(name: String): Int = cursor.getColumnIndex(name)

            val name = col(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
                .takeIf { it >= 0 }?.let { cursor.getString(it) }.orEmpty()
            val number = col(ContactsContract.CommonDataKinds.Phone.NUMBER)
                .takeIf { it >= 0 }?.let { cursor.getString(it) }.orEmpty()
            val contactId = col(ContactsContract.CommonDataKinds.Phone.CONTACT_ID)
                .takeIf { it >= 0 }?.let { cursor.getLong(it) }
            val photoUriString =
                col(ContactsContract.CommonDataKinds.Phone.PHOTO_URI)
                    .takeIf { it >= 0 }?.let { cursor.getString(it) }
                    ?: col(ContactsContract.CommonDataKinds.Phone.PHOTO_THUMBNAIL_URI)
                        .takeIf { it >= 0 }?.let { cursor.getString(it) }

            return mapOf(
                "fullName" to name,
                "phoneNumber" to number,
                "photoPath" to persistContactPhoto(contactId, photoUriString),
            )
        }
        return emptyMap()
    }

    private fun persistContactPhoto(contactId: Long?, photoUriString: String?): String? {
        val candidates = mutableListOf<Uri>()
        if (!photoUriString.isNullOrBlank()) candidates += Uri.parse(photoUriString)
        if (contactId != null && contactId > 0) {
            candidates += ContentUris.withAppendedId(
                ContactsContract.Contacts.CONTENT_URI,
                contactId,
            )
        }

        for (uri in candidates) {
            try {
                val stream = if (uri.toString().contains("/contacts/")) {
                    ContactsContract.Contacts.openContactPhotoInputStream(contentResolver, uri)
                } else {
                    contentResolver.openInputStream(uri)
                } ?: continue

                stream.use { input ->
                    val dir = File(filesDir, "caller_photos").apply { mkdirs() }
                    val outFile = File(dir, "contact_${contactId ?: System.currentTimeMillis()}.jpg")
                    FileOutputStream(outFile).use { output -> input.copyTo(output) }
                    if (outFile.length() > 0) return outFile.absolutePath
                }
            } catch (_: Exception) {
                // Ignore and try next.
            }
        }
        return null
    }

    private fun canUseFullScreenIntent(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return true
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return manager.canUseFullScreenIntent()
    }

    companion object {
        private const val REQUEST_PICK_CONTACT = 0xEC01
        private const val REQUEST_PICK_RINGTONE = 0xEC02

        @Volatile
        private var pendingLaunch: Map<String, String>? = null

        fun storePendingLaunch(
            profileId: String,
            callerName: String,
            callerNumber: String,
            callType: String = "phone",
        ) {
            pendingLaunch = mapOf(
                FakeCallAlarmScheduler.EXTRA_PROFILE_ID to profileId,
                FakeCallAlarmScheduler.EXTRA_CALLER_NAME to callerName,
                FakeCallAlarmScheduler.EXTRA_CALLER_NUMBER to callerNumber,
                FakeCallAlarmScheduler.EXTRA_CALL_TYPE to callType,
            )
        }

        fun takePendingLaunch(): Map<String, String>? {
            val value = pendingLaunch
            pendingLaunch = null
            return value
        }
    }
}
