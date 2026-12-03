package com.example.flutter_webview_example

import android.Manifest
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Guarda a resposta ao Flutter enquanto o Android pede permissão.
    private var permissionResult: MethodChannel.Result? = null
    private val testHandler = Handler(Looper.getMainLooper())
    private val showTest = Runnable { TestNotification.show(applicationContext) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sgi/notifications")
            .setMethodCallHandler { call, result ->
                when {
                    call.method != "scheduleTest" -> result.notImplemented()
                    permissionResult != null -> result.error("busy", "Pedido em curso.", null)
                    Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                        checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                        PackageManager.PERMISSION_GRANTED -> {
                        permissionResult = result
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 101)
                    }
                    else -> scheduleTest(result)
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 101) {
            val result = permissionResult ?: return
            permissionResult = null
            scheduleTest(result)
        }
    }

    private fun scheduleTest(result: MethodChannel.Result) {
        if (!getSystemService(NotificationManager::class.java).areNotificationsEnabled()) {
            result.success(false)
            return
        }

        // Um novo toque reinicia a contagem para evitar notificações duplicadas.
        testHandler.removeCallbacks(showTest)
        testHandler.postDelayed(showTest, 5_000)
        result.success(true)
    }
}
