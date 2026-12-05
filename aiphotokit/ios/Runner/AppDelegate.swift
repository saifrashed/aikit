import Flutter
import Photos
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "aiphotokit/photos", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { call, result in
        guard call.method == "saveImage" else {
          result(FlutterMethodNotImplemented)
          return
        }
        guard let data = call.arguments as? FlutterStandardTypedData,
              let image = UIImage(data: data.data) else {
          result(FlutterError(code: "invalid_image", message: "Invalid image data", details: nil))
          return
        }
        let save: (PHAuthorizationStatus) -> Void = { status in
          let authorized: Bool
          if #available(iOS 14, *) {
            authorized = status == .authorized || status == .limited
          } else {
            authorized = status == .authorized
          }
          guard authorized else {
            DispatchQueue.main.async {
              result(FlutterError(code: "permission_denied", message: "Photos permission denied", details: nil))
            }
            return
          }
          PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAsset(from: image)
          }) { success, error in
            DispatchQueue.main.async {
              if success {
                result(nil)
              } else {
                result(FlutterError(code: "save_failed", message: error?.localizedDescription ?? "Could not save image", details: nil))
              }
            }
          }
        }
        if #available(iOS 14, *) {
          PHPhotoLibrary.requestAuthorization(for: .addOnly, handler: save)
        } else {
          PHPhotoLibrary.requestAuthorization(save)
        }
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
