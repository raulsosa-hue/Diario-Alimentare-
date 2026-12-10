package it.raul.diarioalimentare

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
            "it.raul.diarioAlimentare/privacy",
        ).setMethodCallHandler { call, result ->
            if (call.method != "openPrivacyPolicy") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val policyUrl = "https://raulsosa-hue.github.io/Diario-Alimentare-/privacy-policy.html"
            try {
                startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(policyUrl)))
                result.success(true)
            } catch (_: ActivityNotFoundException) {
                result.success(false)
            } catch (_: SecurityException) {
                result.success(false)
            }
        }
    }
}
