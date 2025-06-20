//
//  IOSApp.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

@main
struct IOSApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
