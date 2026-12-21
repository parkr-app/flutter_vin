package app.parkr.vin.flutter

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import app.parkr.vin.Vin
import app.parkr.vin.VinError
import app.parkr.vin.toMap
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.util.concurrent.Executors

class FlutterVinPlugin : FlutterPlugin, MethodChannel.MethodCallHandler, ActivityAware,
  PluginRegistry.RequestPermissionsResultListener {
  private lateinit var channel: MethodChannel
  private lateinit var context: Context
  private var activity: ActivityPluginBinding? = null
  private var pendingPermission: MethodChannel.Result? = null
  private val executor = Executors.newSingleThreadExecutor()
  private val main = Handler(Looper.getMainLooper())

  override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    context = binding.applicationContext
    Vin.framework = "flutter"
    Vin.init(context)
    Vin.useDatabaseAsset(binding.flutterAssets.getAssetFilePathByName("db/vin-db.bin", "flutter_vin"))
    channel = MethodChannel(binding.binaryMessenger, "app.parkr.vin")
    channel.setMethodCallHandler(this)
    binding.platformViewRegistry.registerViewFactory(VIEW_TYPE, VinCameraViewFactory(binding.binaryMessenger))
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
  }

  override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
    val text = call.arguments as? String ?: ""
    when (call.method) {
      "isValid" -> result.success(Vin.isValid(text))
      "decode" -> result.success(Vin.decode(text)?.toMap())
      "findInText" -> result.success(Vin.findInText(text))
      "scanImage" -> background(result) { Vin.scanImage(context, text).map { it.toMap() } }
      "setTelemetryEnabled" -> {
        Vin.setTelemetryEnabled(call.arguments as? Boolean ?: true)
        result.success(null)
      }
      "getCameraPermission" -> result.success(permissionState())
      "requestCameraPermission" -> requestPermission(result)
      else -> result.notImplemented()
    }
  }

  private fun background(result: MethodChannel.Result, block: () -> Any?) {
    executor.execute {
      try {
        val value = block()
        main.post { result.success(value) }
      } catch (error: VinError) {
        main.post { result.error(error.code.value, error.message, null) }
      } catch (error: Exception) {
        main.post { result.error(VinError.Code.FILE.value, error.message, null) }
      }
    }
  }

  private fun permissionState(): String {
    if (ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) return "granted"
    val current = activity?.activity ?: return "undetermined"
    val asked = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).getBoolean("askedCamera", false)
    return if (asked && !ActivityCompat.shouldShowRequestPermissionRationale(current, Manifest.permission.CAMERA)) "denied" else "undetermined"
  }

  private fun requestPermission(result: MethodChannel.Result) {
    val current: Activity = activity?.activity ?: return result.success(permissionState())
    if (permissionState() == "granted") return result.success("granted")
    pendingPermission?.success(permissionState())
    pendingPermission = result
    context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE).edit().putBoolean("askedCamera", true).apply()
    ActivityCompat.requestPermissions(current, arrayOf(Manifest.permission.CAMERA), REQUEST_CODE)
  }

  override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
    if (requestCode != REQUEST_CODE) return false
    val granted = grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED
    pendingPermission?.success(if (granted) "granted" else "denied")
    pendingPermission = null
    return true
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding
    binding.addRequestPermissionsResultListener(this)
  }

  override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

  override fun onDetachedFromActivity() {
    activity?.removeRequestPermissionsResultListener(this)
    activity = null
  }

  companion object {
    const val VIEW_TYPE = "app.parkr.vin/camera"
    private const val PREFERENCES = "app.parkr.vin.flutter"
    private const val REQUEST_CODE = 0x56_49
  }
}
