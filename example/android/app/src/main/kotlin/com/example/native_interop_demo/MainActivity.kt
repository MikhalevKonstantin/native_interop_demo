package com.example.native_interop_demo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The "old way": a platform channel, used by the FFI-vs-channel benchmark.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "demo/add_one")
            .setMethodCallHandler { call, result ->
                if (call.method == "addOne") {
                    result.success((call.arguments as Number).toLong() + 1)
                } else {
                    result.notImplemented()
                }
            }
    }
}
