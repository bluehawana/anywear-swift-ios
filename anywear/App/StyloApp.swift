//
//  anywearApp.swift
//  anywear
//
//  Updated main app entry point for the redesigned photo editing platform
//

import SwiftUI

@main
struct anywearApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}