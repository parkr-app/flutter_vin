import UIKit
import VinKit

func rect(_ map: [String: Any]) -> CGRect {
  func value(_ key: String) -> CGFloat { CGFloat((map[key] as? NSNumber)?.doubleValue ?? 0) }
  return CGRect(x: value("x"), y: value("y"), width: value("width"), height: value("height"))
}

private func color(_ value: Any?) -> UIColor? {
  guard let number = value as? NSNumber else { return nil }
  let argb = UInt32(truncatingIfNeeded: number.int64Value)
  return UIColor(
    red: CGFloat((argb >> 16) & 0xFF) / 255,
    green: CGFloat((argb >> 8) & 0xFF) / 255,
    blue: CGFloat(argb & 0xFF) / 255,
    alpha: CGFloat((argb >> 24) & 0xFF) / 255
  )
}

func overlayStyle(_ map: [String: Any]) -> VinOverlayStyle {
  var style = VinOverlayStyle()
  func number(_ key: String) -> CGFloat? { (map[key] as? NSNumber).map { CGFloat($0.doubleValue) } }
  style.boxColor = color(map["boxColor"]) ?? style.boxColor
  style.boxBorderWidth = number("boxBorderWidth") ?? style.boxBorderWidth
  style.boxCornerRadius = number("boxCornerRadius") ?? style.boxCornerRadius
  style.labelBackgroundColor = color(map["labelBackgroundColor"])
  style.labelTextColor = color(map["labelTextColor"]) ?? style.labelTextColor
  style.labelFontSize = number("labelFontSize") ?? style.labelFontSize
  style.showLabel = map["showLabel"] as? Bool ?? style.showLabel
  return style
}
