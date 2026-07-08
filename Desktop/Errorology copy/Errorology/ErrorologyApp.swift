//
//  ErrorologyApp.swift
//  Errorology
//
//  Created by Manisha on 11/06/26.
//

import SwiftUI

// MARK: - AppDelegate for Orientation Locking
/// Allows the camera to force portrait mode while the rest of the app
/// respects whatever orientations are set in the target's Info.plist.
class AppDelegate: NSObject, UIApplicationDelegate {
    /// Set this to `.portrait` before presenting the camera,
    /// and back to `.all` (or `.portrait`) when the camera dismisses.
    static var orientationLock: UIInterfaceOrientationMask = .portrait

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return AppDelegate.orientationLock
    }
}

@main
struct ErrorologyApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(.orange)
        }
    }
}
