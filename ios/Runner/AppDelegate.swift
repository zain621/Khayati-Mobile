import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Min iOS 13.0 (Xcode 26.5). Google Maps only — do NOT touch Firebase Messaging here.
    // Dart Firebase.initializeApp() configures Firebase; early Messaging.messaging()
    // before that can SIGABRT on App Store / TestFlight launches.
    GMSServices.provideAPIKey("AIzaSyCvseW5w3kbwOJ_tRUi1mDHLMnB1MjGYzE")

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
