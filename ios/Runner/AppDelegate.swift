import AudioToolbox
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // The sound and vibration of an alert that the app shows while it is open.
    let alert = FlutterMethodChannel(
      name: "gebha/alert",
      binaryMessenger: engineBridge.applicationRegistrar.messenger())
    alert.setMethodCallHandler { call, result in
      guard call.method == "play" else {
        result(FlutterMethodNotImplemented)
        return
      }
      // The sound of a new message. It obeys the silent switch.
      AudioServicesPlayAlertSound(SystemSoundID(1007))
      result(nil)
    }
  }
}
