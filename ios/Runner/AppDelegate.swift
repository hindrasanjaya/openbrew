import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var player: AVAudioPlayer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BrewCadenceTimer") else {
      return
    }
    let channel = FlutterMethodChannel(name: "brewcadence/timer", binaryMessenger: registrar.messenger())
    let key = registrar.lookupKey(forAsset: "assets/step.wav")
    if let path = Bundle.main.path(forResource: key, ofType: nil) {
      player = try? AVAudioPlayer(contentsOf: URL(fileURLWithPath: path))
    }
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "awake":
        UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
        result(nil)
      case "cue":
        guard let player = self?.player, player.play() else {
          result(FlutterError(code: "audio", message: "Cue unavailable", details: nil))
          return
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
