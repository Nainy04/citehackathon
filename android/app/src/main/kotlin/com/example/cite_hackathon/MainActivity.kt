package com.example.cite_hackathon

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.example.cite_hackathon/maps",
        ).setMethodCallHandler { call, result ->
            if (call.method != "openMaps") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            val lat = call.argument<Double>("latitude")
            val lng = call.argument<Double>("longitude")
            val label = call.argument<String>("label")?.trim().orEmpty()

            if (lat == null || lng == null) {
                result.error("INVALID_ARGS", "Missing latitude or longitude", null)
                return@setMethodCallHandler
            }

            val query = if (label.isEmpty()) {
                "$lat,$lng"
            } else {
                "$lat,$lng(${Uri.encode(label)})"
            }
            val geoUri = Uri.parse("geo:$lat,$lng?q=$query")

            try {
                startActivity(Intent(Intent.ACTION_VIEW, geoUri))
                result.success(true)
            } catch (_: ActivityNotFoundException) {
                result.success(false)
            }
        }
    }
}
