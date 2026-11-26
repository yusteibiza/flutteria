package com.yuste.hardware_monitor

import android.net.TrafficStats
import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "socModel" -> result.success(readSystemProperty("ro.soc.model"))
                "logicalCores" -> result.success(Runtime.getRuntime().availableProcessors())
                "processCpuTimes" -> result.success(
                    listOf(SystemClock.elapsedRealtime(), Process.getElapsedCpuTime())
                )
                "networkBytes" -> {
                    val received = TrafficStats.getTotalRxBytes()
                    val sent = TrafficStats.getTotalTxBytes()
                    if (received < 0 || sent < 0) {
                        result.success(null)
                    } else {
                        result.success(listOf(received, sent))
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun readSystemProperty(key: String): String? {
        return try {
            val clazz = Class.forName("android.os.SystemProperties")
            val get = clazz.getMethod("get", String::class.java)
            (get.invoke(null, key) as? String)?.trim()?.ifEmpty { null }
        } catch (_: Exception) {
            null
        }
    }

    private companion object {
        const val CHANNEL = "hardware_monitor/system"
    }
}
