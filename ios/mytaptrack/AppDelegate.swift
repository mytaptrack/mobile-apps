//
//  AppDelegate.swift
//  IOS
//
//  Created by Nikody Keating on 12/17/22.
//

import Foundation
import UIKit
import SwiftUI
import Amplify
import AWSCognitoAuthPlugin
import AWSAPIPlugin
import AWSDataStorePlugin
import AVFoundation // Import AVFoundation to use the camera

var utcDateFormatter = DateFormatter()

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        print("AppDelegate: application(_:didFinishLaunchingWithOptions:) called")
        
        // Check if app was launched with a URL
        if let url = launchOptions?[UIApplication.LaunchOptionsKey.url] as? URL {
            print("AppDelegate: App launched with URL: \(url)")
            print("AppDelegate: URL scheme: \(url.scheme ?? "nil")")
            print("AppDelegate: URL host: \(url.host ?? "nil")")
            print("AppDelegate: URL absoluteString: \(url.absoluteString)")
        } else {
            print("AppDelegate: App launched without URL")
        }
        
        print("Constructing date format");
        utcDateFormatter.dateStyle = .medium
        utcDateFormatter.timeStyle = .medium
        utcDateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";

        // The default timeZone on DateFormatter is the device's
        // local time zone. Set timeZone to UTC to get UTC time.
        utcDateFormatter.timeZone = TimeZone(abbreviation: "UTC")

        // Printing a Date
        let date = Date()
        print(utcDateFormatter.string(from: date))
        if(ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] != "1") {
            print("Getting push token");
            registerForPushNotifications();
        }
        UNUserNotificationCenter.current().delegate = self;
        loadDeviceSettings(token: "")
        
        return true
    }
    
    func application(_ application: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        print("AppDelegate: application(_:open:options:) called with URL: \(url)")
        print("AppDelegate: URL scheme: \(url.scheme ?? "nil")")
        print("AppDelegate: URL host: \(url.host ?? "nil")")
        print("AppDelegate: URL absoluteString: \(url.absoluteString)")
        print("AppDelegate: Options: \(options)")
        
        // Use the shared URL handler
        let result = URLHandler.shared.handleURL(url)
        print("AppDelegate: URL handling result: \(result)")
        return result
    }
    
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        print("AppDelegate: application(_:continue:restorationHandler:) called")
        print("AppDelegate: User activity type: \(userActivity.activityType)")
        
        if let url = userActivity.webpageURL {
            print("AppDelegate: User activity URL: \(url)")
            print("AppDelegate: URL scheme: \(url.scheme ?? "nil")")
            print("AppDelegate: URL host: \(url.host ?? "nil")")
            print("AppDelegate: URL absoluteString: \(url.absoluteString)")
            
            let result = URLHandler.shared.handleURL(url)
            print("AppDelegate: User activity URL handling result: \(result)")
            return result
        }
        
        return false
    }
    
    func application(
      _ application: UIApplication,
      didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
        let token = tokenParts.joined()
        print("Device Token: \(token)")
        loadDeviceSettings(token: token)
    }
    
    func application(
      _ application: UIApplication,
      didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        loadDeviceSettings(token: "")
        print("Failed to register: \(error)")
    }
    
    func loadDeviceSettings(token: String) {
        let api = ApiClient.Instance();
        api.token = token;
        
        if(ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1") {
            api.deviceId = "64742540-D752-4423-A02B-2229F0AC2274"
        } else {
            api.deviceId = getUUID()!;
        }
        api.deviceName = UIDevice.current.name;
        print("Device Id: \(api.deviceId)");
        print("Device Name: \(api.deviceName)");
        Task {
            let targets = TrackingTargets.Instance()
            do {
                try await targets.load()
                // targets.loadDemo()
            } catch {
                print(error)
            }
        }
    }
    
    func registerForPushNotifications() {
        print("Requesting user approval")
        //1
        UNUserNotificationCenter.current()
            //2
            .requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
              //3
                print("Permission granted: \(granted)")
                guard granted else {
                    self.loadDeviceSettings(token: "")
                    return
                }
                self.getNotificationSettings()
            }
    }
    
    func getNotificationSettings() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            print("Notification settings: \(settings)")
            guard settings.authorizationStatus == .authorized else { return }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications();
            }
        }
    }
    
    /// Creates a new unique user identifier or retrieves the last one created
    func getUUID() -> String? {

        // create a keychain helper instance
        let keychain = KeychainAccess()

        // this is the key we'll use to store the uuid in the keychain
        let uuidKey = "deviceUID"

        // check if we already have a uuid stored, if so return it
        if let uuid = try? keychain.queryKeychainData(itemKey: uuidKey), uuid != nil {
            return uuid
        }

        // generate a new id
        guard let newId = UIDevice.current.identifierForVendor?.uuidString else {
            return nil
        }

        // store new identifier in keychain
        try? keychain.addKeychainData(itemKey: uuidKey, itemValue: newId)

        // return new id
        return newId
    }
    
    // This function will be called right after user tap on the notification
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        print("app opened from PushNotification tap");
        center.getDeliveredNotifications { notifications in
            print("Notifications \(notifications)");
            let tracking = TrackingTargets.Instance();
            notifications.forEach { notification in
                let body = notification.request.content.body;
                tracking.addNotification(body);
            }
        };
        // Set badge count to 0
        center.setBadgeCount(0)
        center.removeAllDeliveredNotifications()
        completionHandler();
    }
}