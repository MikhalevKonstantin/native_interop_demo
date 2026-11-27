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

    // The "old way": a platform channel, used by the FFI-vs-channel benchmark.
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AddOneChannel")
    else { return }
    let channel = FlutterMethodChannel(
      name: "demo/add_one", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      if call.method == "addOne", let value = call.arguments as? Int {
        result(value + 1)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
