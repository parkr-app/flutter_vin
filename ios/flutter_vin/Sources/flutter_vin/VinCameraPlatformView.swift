import Flutter
import UIKit
import VinKit

final class VinCameraViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
  }

  func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
    let channel = FlutterMethodChannel(name: "\(FlutterVinPlugin.viewType)/\(viewId)", binaryMessenger: messenger)
    return VinCameraPlatformView(frame: frame, channel: channel, props: args as? [String: Any])
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }
}

final class VinCameraPlatformView: NSObject, FlutterPlatformView {
  private let camera: VinCameraView
  private let channel: FlutterMethodChannel

  init(frame: CGRect, channel: FlutterMethodChannel, props: [String: Any]?) {
    camera = VinCameraView(frame: frame)
    self.channel = channel
    super.init()
    camera.clipsToBounds = true
    camera.onVin = { [weak self] result in self?.send("onVin", result.dictionary) }
    camera.onError = { [weak self] error in self?.send("onError", ["code": error.code.rawValue, "message": error.message]) }
    if let props { apply(props) }
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "update", let props = call.arguments as? [String: Any] else {
        return result(FlutterMethodNotImplemented)
      }
      self?.apply(props)
      result(nil)
    }
  }

  deinit {
    channel.setMethodCallHandler(nil)
    camera.isActive = false
  }

  func view() -> UIView { camera }

  private func apply(_ props: [String: Any]) {
    func value<T>(_ key: String) -> T? { props[key] as? T }
    camera.torch = value("torch") ?? false
    camera.zoom = (value("zoom") as NSNumber?)?.doubleValue ?? 1
    camera.throttle = (value("throttle") as NSNumber?)?.doubleValue ?? VinCameraView.defaultThrottle
    camera.showOverlay = value("showOverlay") ?? true
    camera.overlayStyle = (value("overlayStyle") as [String: Any]?).map(overlayStyle) ?? VinOverlayStyle()
    camera.region = (value("region") as [String: Any]?).map(rect)
    camera.showRegion = value("showRegion") ?? true
    camera.showFps = value("showFps") ?? false
    camera.mockImage = value("mockImage")
    camera.scansBarcodes = value("scansBarcodes") ?? true
    camera.scansText = value("scansText") ?? true
    camera.isActive = value("isActive") ?? true
  }

  private func send(_ method: String, _ arguments: [String: Any]) {
    DispatchQueue.main.async { self.channel.invokeMethod(method, arguments: arguments) }
  }
}
