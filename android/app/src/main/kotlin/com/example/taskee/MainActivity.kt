package com.localhostsoftwares.notes

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channel = "com.localhostsoftwares.notes/icon"

    private val timerBuckets = listOf(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 45)

    private val aliases: Map<String?, String> = buildMap {
        put(null, ".MainActivityDefault")
        put("AppIcon-Dark", ".MainActivityDark")
        put("AppIcon-Vibrant", ".MainActivityVibrant")
        timerBuckets.forEach { put("Timer-$it", ".MainActivityTimer$it") }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "supportsIcons" -> result.success(true)
                    "getIcon" -> result.success(getCurrentIcon())
                    "setIcon" -> {
                        val iconName = call.arguments as? String
                        switchIcon(iconName)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun switchIcon(iconName: String?) {
        val pkg = packageName
        val target = aliases[iconName] ?: ".MainActivityDefault"
        if (android.os.Build.VERSION.SDK_INT >= 33) {
            // Atomic batch: no intermediate moment without a launcher entry,
            // so the system never kills the running task.
            val settings = aliases.values.map { alias ->
                PackageManager.ComponentEnabledSetting(
                    ComponentName(pkg, "$pkg$alias"),
                    if (alias == target) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                    else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP,
                )
            }
            packageManager.setComponentEnabledSettings(settings)
        } else {
            // Enable the new icon first so a launcher entry always exists —
            // disabling all entries first gets the app task killed.
            packageManager.setComponentEnabledSetting(
                ComponentName(pkg, "$pkg$target"),
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
                PackageManager.DONT_KILL_APP,
            )
            aliases.values.filter { it != target }.forEach { alias ->
                packageManager.setComponentEnabledSetting(
                    ComponentName(pkg, "$pkg$alias"),
                    PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                    PackageManager.DONT_KILL_APP,
                )
            }
        }
    }

    private fun getCurrentIcon(): String? {
        val pkg = packageName
        aliases.forEach { (name, alias) ->
            val state = packageManager.getComponentEnabledSetting(
                ComponentName(pkg, "$pkg$alias"),
            )
            if (state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED) return name
        }
        return null
    }
}
