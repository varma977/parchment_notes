import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }

    let controller = window?.rootViewController as! FlutterViewController
    let iconChannel = FlutterMethodChannel(
      name: "com.localhostsoftwares.notes/icon",
      binaryMessenger: controller.binaryMessenger
    )

    iconChannel.setMethodCallHandler { (call, result) in
      guard #available(iOS 10.3, *) else {
        result(FlutterError(code: "NOT_SUPPORTED", message: "iOS 10.3+ required", details: nil))
        return
      }
      switch call.method {
      case "supportsIcons":
        result(UIApplication.shared.supportsAlternateIcons)
      case "getIcon":
        result(UIApplication.shared.alternateIconName)
      case "setIcon":
        let iconName = call.arguments as? String
        UIApplication.shared.setAlternateIconName(iconName) { error in
          if let error = error {
            result(FlutterError(code: "ICON_ERROR", message: error.localizedDescription, details: nil))
          } else {
            result(nil)
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
