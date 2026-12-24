package com.samicon.samsung_icons

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val CHANNEL = "samsung_icons/apps"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "getApps" -> result.success(getInstalledApps())
                        "launchApp" -> {
                            val pkg = call.argument<String>("package")
                            if (pkg == null) {
                                result.error("NO_PKG", "package required", null)
                            } else {
                                val intent = packageManager.getLaunchIntentForPackage(pkg)
                                if (intent == null) {
                                    result.error("NO_INTENT", "cannot launch", null)
                                } else {
                                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                    startActivity(intent)
                                    result.success(true)
                                }
                            }
                        }
                        "openAppInfo" -> {
                            val pkg = call.argument<String>("package")
                            if (pkg == null) {
                                result.error("NO_PKG", "package required", null)
                            } else {
                                val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                                intent.data = Uri.parse("package:$pkg")
                                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                                startActivity(intent)
                                result.success(true)
                            }
                        }
                        "isDefaultLauncher" -> {
                            val intent = Intent(Intent.ACTION_MAIN).apply {
                                addCategory(Intent.CATEGORY_HOME)
                            }
                            val ri = packageManager.resolveActivity(
                                intent, android.content.pm.PackageManager.MATCH_DEFAULT_ONLY
                            )
                            val currentPkg = ri?.activityInfo?.packageName
                            result.success(currentPkg == packageName)
                        }
                        "openDefaultLauncherSettings" -> {
                            val intent = Intent(Settings.ACTION_HOME_SETTINGS)
                            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(intent)
                            result.success(true)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("ERR", e.message, null)
                }
            }
    }

    private fun getInstalledApps(): List<Map<String, Any?>> {
        val pm = packageManager
        val intent = Intent(Intent.ACTION_MAIN, null).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        val apps = pm.queryIntentActivities(intent, 0)
        val list = mutableListOf<Map<String, Any?>>()
        val seen = mutableSetOf<String>()
        for (info in apps) {
            val pkg = info.activityInfo.packageName
            if (!seen.add(pkg)) continue
            val name = info.loadLabel(pm).toString()
            val icon = info.loadIcon(pm)
            list.add(mapOf(
                "name" to name,
                "package" to pkg,
                "icon" to drawableToBytes(icon)
            ))
        }
        list.sortBy { (it["name"] as String).lowercase() }
        return list
    }

    private fun drawableToBytes(drawable: Drawable): ByteArray {
        val size = 256
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(canvas)
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        return stream.toByteArray()
    }
}
