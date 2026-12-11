import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let privacy = FlutterMethodChannel(
      name: "it.raul.diarioAlimentare/privacy",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    privacy.setMethodCallHandler { call, result in
      guard call.method == "openPrivacyPolicy" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let url = URL(string: "https://raulsosa-hue.github.io/Diario-Alimentare-/privacy-policy.html") else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    }
  }
}
