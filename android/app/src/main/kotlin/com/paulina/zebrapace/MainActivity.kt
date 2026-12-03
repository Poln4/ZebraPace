package com.paulina.zebrapace

import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity (not FlutterActivity): both the health package's
// Health Connect permission request and local_auth's biometric prompt need
// a ComponentActivity/FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    // Edge-to-edge on every Android version, not only 15+ (where targeting
    // SDK 35 forces it). Flutter's SafeArea and the tab bar already read
    // the system insets, so content stays clear of the status and
    // navigation bars.
    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android's counterpart to iOS's `app-settings:` URL: Health Connect
        // won't re-show its permission sheet once access is granted, so the
        // only way to change it later is Health Connect's own settings.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "zebrapace/health_settings")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    result.success(openHealthConnectSettings())
                } else {
                    result.notImplemented()
                }
            }
        // ZebraPace ↔ ZebraUp shared container: Dart hands over the outbox
        // JSON; SharedDataProvider serves it to ZebraUp only.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SharedContainer.CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "publish" -> {
                        val json = call.argument<String>("json")
                        if (json == null) {
                            result.error("bad_args", "json missing", null)
                        } else {
                            SharedContainer.writeOutbox(applicationContext, json)
                            result.success(null)
                        }
                    }
                    "clear" -> {
                        SharedContainer.clearOutbox(applicationContext)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        // Home-screen widget: today's snapshot from Dart (TodayWidget.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TodayWidget.CHANNEL)
            .setMethodCallHandler { call, result ->
                val json = call.argument<String>("json")
                if (call.method == "update" && json != null) {
                    TodayWidget.save(applicationContext, json)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        // Pacing alerts: today's thresholds from Dart, checked by
        // PacingAlertWorker while the app is closed (PacingAlerts.kt).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PacingAlerts.CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "configure") {
                    val json = call.argument<String>("snapshot")
                    if (json == null) {
                        result.error("bad_args", "snapshot missing", null)
                    } else {
                        PacingAlerts.configure(applicationContext, json)
                        result.success(null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }

    // Android 14+ ships Health Connect inside the OS, which only answers the
    // framework actions; the androidx action is for the separate Health
    // Connect app on Android 13 and below. Tries this app's own permission
    // page first, then Health Connect's home, then the old action.
    private fun openHealthConnectSettings(): Boolean {
        val candidates = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            candidates += Intent("android.health.connect.action.MANAGE_HEALTH_PERMISSIONS")
                .putExtra(Intent.EXTRA_PACKAGE_NAME, packageName)
            candidates += Intent("android.health.connect.action.HEALTH_HOME_SETTINGS")
        }
        candidates += Intent("androidx.health.ACTION_HEALTH_CONNECT_SETTINGS")
        for (intent in candidates) {
            try {
                startActivity(intent)
                return true
            } catch (e: ActivityNotFoundException) {
                // try the next one
            } catch (e: SecurityException) {
                // try the next one
            }
        }
        return false
    }
}
