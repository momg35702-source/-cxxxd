package com.remote.two

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.content.Context
import android.content.Intent
import android.provider.Settings
import android.view.accessibility.AccessibilityEvent
import android.graphics.Path
import android.os.Build
import java.lang.ref.WeakReference

/** User must enable this service manually in Android Settings. Commands are accepted only for an approved session. */
class RemoteInputService : AccessibilityService() {
    override fun onAccessibilityEvent(event: AccessibilityEvent?) = Unit
    override fun onInterrupt() = Unit
    override fun onServiceConnected() { instance = WeakReference(this) }
    override fun onDestroy() { instance = null; super.onDestroy() }

    private fun execute(action: String, x: Float?, y: Float?): Boolean {
        return when (action) {
            "back" -> performGlobalAction(GLOBAL_ACTION_BACK)
            "home" -> performGlobalAction(GLOBAL_ACTION_HOME)
            "recents" -> performGlobalAction(GLOBAL_ACTION_RECENTS)
            "tap", "longPress" -> {
                if (x == null || y == null) return false
                val path = Path().apply { moveTo(x, y) }
                val duration = if (action == "longPress") 900L else 80L
                val gesture = GestureDescription.Builder().addStroke(GestureDescription.StrokeDescription(path, 0, duration)).build()
                dispatchGesture(gesture, null, null)
            }
            "swipe" -> {
                if (x == null || y == null) return false
                val path = Path().apply { moveTo(x, y); lineTo(x + 180f, y + 180f) }
                dispatchGesture(GestureDescription.Builder().addStroke(GestureDescription.StrokeDescription(path, 0, 350)).build(), null, null)
            }
            else -> false
        }
    }

    companion object {
        @Volatile private var instance: WeakReference<RemoteInputService>? = null
        fun perform(action: String, x: Float?, y: Float?): Boolean = instance?.get()?.execute(action, x, y) ?: false
        fun isEnabled(context: Context): Boolean {
            val enabled = Settings.Secure.getString(context.contentResolver, Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES) ?: return false
            return enabled.split(':').any { it.contains(context.packageName + "/" + RemoteInputService::class.java.name, true) }
        }
    }
}
