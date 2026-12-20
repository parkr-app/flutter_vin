package app.parkr.vin.flutter

import android.graphics.RectF
import app.parkr.vin.VinOverlayStyle

private fun Map<String, Any?>.float(key: String): Float? = (this[key] as? Number)?.toFloat()

internal fun rect(map: Map<String, Any?>): RectF {
  val x = map.float("x") ?: 0f
  val y = map.float("y") ?: 0f
  return RectF(x, y, x + (map.float("width") ?: 0f), y + (map.float("height") ?: 0f))
}

internal fun overlayStyle(map: Map<String, Any?>): VinOverlayStyle {
  val defaults = VinOverlayStyle()
  fun color(key: String): Int? = (map[key] as? Number)?.toLong()?.toInt()
  return VinOverlayStyle(
    boxColor = color("boxColor") ?: defaults.boxColor,
    boxBorderWidth = map.float("boxBorderWidth") ?: defaults.boxBorderWidth,
    boxCornerRadius = map.float("boxCornerRadius") ?: defaults.boxCornerRadius,
    labelBackgroundColor = color("labelBackgroundColor"),
    labelTextColor = color("labelTextColor") ?: defaults.labelTextColor,
    labelFontSize = map.float("labelFontSize") ?: defaults.labelFontSize,
    showLabel = map["showLabel"] as? Boolean ?: defaults.showLabel,
  )
}
