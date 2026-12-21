import AVFoundation
import Flutter
import UIKit
import VinKit

public final class FlutterVinPlugin: NSObject, FlutterPlugin {
  static let viewType = "app.parkr.vin/camera"
  private let queue = DispatchQueue(label: "app.parkr.vin.flutter", qos: .userInitiated)

  public static func register(with registrar: FlutterPluginRegistrar) {
    Vin.framework = "flutter"
    let database = registrar.lookupKey(forAsset: "db/vin-db.bin", fromPackage: "flutter_vin")
    if let path = Bundle.main.path(forResource: database, ofType: nil) {
      Vin.useDatabase(at: URL(fileURLWithPath: path))
    }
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
      background(result) {
        guard let url = text.hasPrefix("/") ? URL(fileURLWithPath: text) : URL(string: text) else {
          throw VinError(.file, "Invalid image path \(text)")
        }
        return try Vin.scanImage(contentsOf: url).map(\.dictionary)
      }
    case "setTelemetryEnabled":
      Vin.setTelemetryEnabled(call.arguments as? Bool ?? true)
      result(nil)
    case "getCameraPermission":
      result(permissionState())
    case "requestCameraPermission":
      AVCaptureDevice.requestAccess(for: .video) { _ in
        DispatchQueue.main.async { result(self.permissionState()) }
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func background(_ result: @escaping FlutterResult, _ body: @escaping () throws -> Any?) {
    queue.async {
      do {
        let value = try body()
        DispatchQueue.main.async { result(value) }
      } catch let error as VinError {
        DispatchQueue.main.async { result(FlutterError(code: error.code.rawValue, message: error.message, details: nil)) }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: VinError.Code.file.rawValue, message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  private func permissionState() -> String {
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized: return "granted"
    case .notDetermined: return "undetermined"
    default: return "denied"
    }
  }
}
