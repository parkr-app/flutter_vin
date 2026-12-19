import AVFoundation
import Flutter
import UIKit
import VinKit

public final class FlutterVinPlugin: NSObject, FlutterPlugin {
  static let viewType = "app.parkr.vin/camera"
  private let queue = DispatchQueue(label: "app.parkr.vin.flutter", qos: .userInitiated)

  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "app.parkr.vin", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(FlutterVinPlugin(), channel: channel)
    registrar.register(VinCameraViewFactory(messenger: registrar.messenger()), withId: viewType)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let text = call.arguments as? String ?? ""
    switch call.method {
    case "isValid":
      result(Vin.isValid(text))
    case "decode":
      result(Vin.decode(text)?.dictionary)
    case "findInText":
      result(Vin.find(inText: text))
    case "scanImage":
      queue.async {
        let url = text.hasPrefix("/") ? URL(fileURLWithPath: text) : URL(string: text)
        do {
          guard let url else { throw VinError(.file, "Invalid image path \(text)") }
          let found = try Vin.scanImage(contentsOf: url).map(\.dictionary)
          DispatchQueue.main.async { result(found) }
        } catch let error as VinError {
          DispatchQueue.main.async { result(FlutterError(code: error.code.rawValue, message: error.message, details: nil)) }
        } catch {
          DispatchQueue.main.async { result(FlutterError(code: VinError.Code.file.rawValue, message: error.localizedDescription, details: nil)) }
        }
      }
    case "requestCameraPermission":
      AVCaptureDevice.requestAccess(for: .video) { granted in
        DispatchQueue.main.async { result(granted) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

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
    camera.onVin = { [weak self] in self?.channel.invokeMethod("onVin", arguments: $0.dictionary) }
    camera.onError = { [weak self] in
      self?.channel.invokeMethod("onError", arguments: ["code": $0.code.rawValue, "message": $0.message])
    }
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
    camera.isActive = props["isActive"] as? Bool ?? true
    camera.torch = props["torch"] as? Bool ?? false
    camera.scansBarcodes = props["scansBarcodes"] as? Bool ?? true
    camera.scansText = props["scansText"] as? Bool ?? true
  }
}
