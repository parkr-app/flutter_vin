package app.parkr.vin.flutter

import android.content.Context
import android.view.View
import app.parkr.vin.DEFAULT_THROTTLE
import app.parkr.vin.VinCameraView
import app.parkr.vin.VinOverlayStyle
import app.parkr.vin.toMap
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class VinCameraViewFactory(private val messenger: BinaryMessenger) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
  override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
    @Suppress("UNCHECKED_CAST")
    val props = args as? Map<String, Any?>
    return VinCameraPlatformView(context, MethodChannel(messenger, "${FlutterVinPlugin.VIEW_TYPE}/$viewId"), props)
  }
}

class VinCameraPlatformView(context: Context, private val channel: MethodChannel, props: Map<String, Any?>?) : PlatformView {
  private val camera = VinCameraView(context)

  init {
    camera.onVin = { send("onVin", it.toMap()) }
    camera.onError = { send("onError", mapOf("code" to it.code.value, "message" to (it.message ?: ""))) }
    props?.let(::apply)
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

  @Suppress("UNCHECKED_CAST")
  private fun apply(props: Map<String, Any?>) {
    camera.torch = props["torch"] as? Boolean ?: false
    camera.zoom = (props["zoom"] as? Number)?.toDouble() ?: 1.0
    camera.throttle = (props["throttle"] as? Number)?.toLong() ?: DEFAULT_THROTTLE
    camera.showOverlay = props["showOverlay"] as? Boolean ?: true
    camera.overlayStyle = (props["overlayStyle"] as? Map<String, Any?>)?.let(::overlayStyle) ?: VinOverlayStyle()
    camera.region = (props["region"] as? Map<String, Any?>)?.let(::rect)
    camera.showRegion = props["showRegion"] as? Boolean ?: true
    camera.showFps = props["showFps"] as? Boolean ?: false
    camera.mockImage = props["mockImage"] as? String
    camera.scansBarcodes = props["scansBarcodes"] as? Boolean ?: true
    camera.scansText = props["scansText"] as? Boolean ?: true
    camera.isActive = props["isActive"] as? Boolean ?: true
  }

  private fun send(method: String, arguments: Map<String, Any?>) {
    camera.post { channel.invokeMethod(method, arguments) }
  }

  override fun getView(): View = camera

  override fun dispose() {
    channel.setMethodCallHandler(null)
    camera.isActive = false
  }
}
