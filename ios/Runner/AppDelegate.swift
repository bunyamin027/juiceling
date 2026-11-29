import AppIntents
import Flutter
import UIKit

/// Hands automation actions (from App Intents) to Flutter.
enum PendingAction {
  static let key = "juiceling_pending_action"
  static var channel: FlutterMethodChannel?

  static func post(_ action: String) {
    if let channel {
      channel.invokeMethod("action", arguments: action)
    } else {
      UserDefaults.standard.set(action, forKey: key)
    }
  }

  static func take() -> String? {
    let value = UserDefaults.standard.string(forKey: key)
    UserDefaults.standard.removeObject(forKey: key)
    return value
  }
}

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
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "JuicelingAutomation") else { return }
    let channel = FlutterMethodChannel(name: "juiceling/automation", binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "takePending": result(PendingAction.take())
      default: result(nil)
      }
    }
    PendingAction.channel = channel
  }
}

// MARK: - App Intents (visible in the Shortcuts app)

struct ShowChargingWorldIntent: AppIntent {
  static var title: LocalizedStringResource = "Show Charging World"
  static var description = IntentDescription("Opens Juiceling's full-screen charging show.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    PendingAction.post("charging")
    return .result()
  }
}

struct ChangeWorldIntent: AppIntent {
  static var title: LocalizedStringResource = "Change World"
  static var description = IntentDescription("Switches to the next world and opens the charging show.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    PendingAction.post("next_world")
    return .result()
  }
}

struct LowPowerRecipeIntent: AppIntent {
  static var title: LocalizedStringResource = "Low Power Charging"
  static var description = IntentDescription("Opens the charging show in a lighter, quickly dimming mode.")
  static var openAppWhenRun: Bool = true

  @MainActor
  func perform() async throws -> some IntentResult {
    PendingAction.post("low_power")
    return .result()
  }
}

struct JuicelingShortcuts: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: ShowChargingWorldIntent(),
      phrases: ["Show my \(.applicationName) world", "Start \(.applicationName)"],
      shortTitle: "Charging World",
      systemImageName: "bolt.fill"
    )
    AppShortcut(
      intent: ChangeWorldIntent(),
      phrases: ["Change \(.applicationName) world"],
      shortTitle: "Change World",
      systemImageName: "sparkles"
    )
    AppShortcut(
      intent: LowPowerRecipeIntent(),
      phrases: ["\(.applicationName) low power"],
      shortTitle: "Low Power",
      systemImageName: "leaf.fill"
    )
  }
}
