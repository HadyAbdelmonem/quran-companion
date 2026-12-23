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
    registerBackupExclusionChannel(engineBridge)
  }

  /// Spec §26.2 / PR-04: recordings, downloaded audio, the
  /// recitation model and `recitation.db` (+ SQLite side files)
  /// must not enter iCloud/iTunes backup or device transfer.
  /// Dart (`lib/core/backup_exclusion.dart`) creates the
  /// directories first, then sends their paths here; setting
  /// `isExcludedFromBackup` on a directory covers its contents.
  private func registerBackupExclusionChannel(
    _ engineBridge: FlutterImplicitEngineBridge
  ) {
    guard
      let registrar = engineBridge.pluginRegistry.registrar(
        forPlugin: "QuranCompanionBackupExclusion")
    else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "quran_companion/backup",
      binaryMessenger: registrar.messenger())
    channel.setMethodCallHandler { call, result in
      guard call.method == "excludeFromBackup",
        let paths = call.arguments as? [String]
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      var allExcluded = true
      for path in paths {
        var url = URL(fileURLWithPath: path)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        do {
          try url.setResourceValues(values)
        } catch {
          // A not-yet-created side file (e.g. recitation.db-wal)
          // cannot be flagged; the next app start retries. The
          // failure is reported honestly via `false`.
          allExcluded = false
        }
      }
      result(allExcluded)
    }
  }
}
