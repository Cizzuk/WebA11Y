//
//  WebA11Y.swift
//  WebA11Y
//
//  Created by Cizzuk on 2023/01/05.
//

import SwiftUI
import UIKit

#if canImport(DeclaredAgeRange) && !os(visionOS)
    import DeclaredAgeRange
#endif

// MARK: - Global Constants

let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
let userDefaults = UserDefaults(suiteName: "group.com.tsg0o0.safariweba11y")!

// MARK: - App Entry Point
@main
struct WebA11Y: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    var body: some Scene {
        WindowGroup {
            if #available(iOS 16.0, *) {
                MainView()
                    .requestDeclaredAgeRangeIfNeeded()
                    #if !os(visionOS)
                        .scrollDismissesKeyboard(.interactively)
                    #endif
            } else {
                MainView()
            }
        }
    }
}

// MARK: - App Delegate
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.

        let lastVersion: String = userDefaults.string(forKey: "LastAppVer") ?? ""

        if lastVersion.isEmpty {
            // Get current device accessibility settings

            // Bold Text
            let isBoldTextEnabled = UIAccessibility.isBoldTextEnabled
            userDefaults.set(isBoldTextEnabled, forKey: "boldText")

            // Button Shapes (iOS 26+: Show Borders)
            let isButtonShapesEnabled = UIAccessibility.buttonShapesEnabled
            userDefaults.set(isButtonShapesEnabled, forKey: "buttonShape")
        }

        // Save last opened version
        userDefaults.set(currentVersion, forKey: "LastAppVer")

        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}

extension View {
    func requestDeclaredAgeRangeIfNeeded() -> some View {
        #if canImport(DeclaredAgeRange) && !os(visionOS)
            if #available(iOS 26.2, *) {
                return AnyView(self.modifier(DeclaredAgeRangeRequestModifier()))
            } else {
                return AnyView(self)
            }
        #else
            return AnyView(self)
        #endif
    }
}

#if canImport(DeclaredAgeRange) && !os(visionOS)
    @available(iOS 26.2, *)
    private struct DeclaredAgeRangeRequestModifier: ViewModifier {
        @Environment(\.requestAgeRange) private var requestAgeRange

        func body(content: Content) -> some View {
            content.task {
                await requestAndStoreAgeRange()
            }
        }

        private func requestAndStoreAgeRange() async {
            if userDefaults.object(forKey: "ageRange.lowerBound") != nil
                || userDefaults.object(forKey: "ageRange.upperBound") != nil
                || userDefaults.object(forKey: "ageRange.declaration") != nil
            {
                return
            }

            do {
                guard try await AgeRangeService.shared.isEligibleForAgeFeatures else { return }

                let response = try await requestAgeRange(ageGates: 13, 16, 18)
                switch response {
                case .sharing(let ageRange):
                    if let lowerBound = ageRange.lowerBound {
                        userDefaults.set(lowerBound, forKey: "ageRange.lowerBound")
                    } else {
                        userDefaults.removeObject(forKey: "ageRange.lowerBound")
                    }
                    if let upperBound = ageRange.upperBound {
                        userDefaults.set(upperBound, forKey: "ageRange.upperBound")
                    } else {
                        userDefaults.removeObject(forKey: "ageRange.upperBound")
                    }
                    if let declaration = ageRange.ageRangeDeclaration {
                        userDefaults.set(String(describing: declaration), forKey: "ageRange.declaration")
                    }
                case .declinedSharing:
                    userDefaults.set("declined", forKey: "ageRange.declaration")
                @unknown default:
                    break
                }
            } catch {}
        }
    }
#endif
