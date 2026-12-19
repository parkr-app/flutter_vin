package app.parkr.vin.flutter

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import android.view.View
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import app.parkr.vin.Vin
import app.parkr.vin.VinCameraView
import app.parkr.vin.VinError
import app.parkr.vin.toMap
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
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
      "scanImage" -> executor.execute {
        try {
          val found = Vin.scanImage(context, text).map { it.toMap() }
          main.post { result.success(found) }
        } catch (error: VinError) {
          main.post { result.error(error.code.value, error.message, null) }
        } catch (error: Exception) {
          main.post { result.error(VinError.Code.FILE.value, error.message, null) }
        }
      }
      "requestCameraPermission" -> requestPermission(result)
      else -> result.notImplemented()
    }
  }

  private fun requestPermission(result: MethodChannel.Result) {
    if (ContextCompat.checkSelfPermission(context, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
      return result.success(true)
    }
    val current: Activity = activity?.activity ?: return result.success(false)
    pendingPermission = result
    ActivityCompat.requestPermissions(current, arrayOf(Manifest.permission.CAMERA), PERMISSION_REQUEST)
  }

  override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
    if (requestCode != PERMISSION_REQUEST) return false
    pendingPermission?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
    pendingPermission = null
    return true
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding
    binding.addRequestPermissionsResultListener(this)
  }

  override fun onDetachedFromActivity() {
    activity?.removeRequestPermissionsResultListener(this)
    activity = null
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)

  override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

  companion object {
    const val VIEW_TYPE = "app.parkr.vin/camera"
    private const val PERMISSION_REQUEST = 4721
  }
}

class VinCameraViewFactory(private val messenger: BinaryMessenger) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
  override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
    @Suppress("UNCHECKED_CAST")
    val props = args as? Map<String, Any?> ?: emptyMap()
    return VinCameraPlatformView(context, MethodChannel(messenger, "${FlutterVinPlugin.VIEW_TYPE}/$viewId"), props)
  }
}

class VinCameraPlatformView(context: Context, private val channel: MethodChannel, props: Map<String, Any?>) : PlatformView {
  private val camera = VinCameraView(context)

  init {
    camera.onVin = { channel.invokeMethod("onVin", it.toMap()) }
    camera.onError = { channel.invokeMethod("onError", mapOf("code" to it.code.value, "message" to (it.message ?: ""))) }
    apply(props)
    channel.setMethodCallHandler { call, result ->
      @Suppress("UNCHECKED_CAST")
      val update = call.arguments as? Map<String, Any?>
      if (call.method == "update" && update != null) {
        apply(update)
        result.success(null)
      } else {
        result.notImplemented()
      }
    }
  }

  private fun apply(props: Map<String, Any?>) {
    camera.isActive = props["isActive"] as? Boolean ?: true
    camera.torch = props["torch"] as? Boolean ?: false
    camera.scansBarcodes = props["scansBarcodes"] as? Boolean ?: true
    camera.scansText = props["scansText"] as? Boolean ?: true
  }

  override fun getView(): View = camera

  override fun dispose() {
    channel.setMethodCallHandler(null)
    camera.isActive = false
  }
}
