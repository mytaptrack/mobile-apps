//
//  URLHandler.swift
//  mytaptrack
//
//  Created by AI Assistant
//

import Foundation
import UIKit

class URLHandler {
    static let shared = URLHandler()
    
    private init() {}
    
    func handleURL(_ url: URL) -> Bool {
        // Handle URL opening here
        print("URLHandler: App opened with URL: \(url)")
        
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let scheme = components.scheme,
              let host = components.host else {
            print("URLHandler: Invalid URL format")
            return false
        }
        
        print("URLHandler: URL scheme: \(scheme), host: \(host)")
        
        // Only handle mytaptrack URLs
        guard scheme == "mytaptrack" else {
            print("URLHandler: Unsupported URL scheme: \(scheme)")
            return false
        }
        
        print("URLHandler: Handling mytaptrack URL with host: \(host)")
        
        switch host {
        case "config":
            handleConfigUrl(url: url)
            return true
        case "settings":
            handleSettingsUrl(url: url)
            return true
        case "student":
            handleStudentUrl(url: url)
            return true
        default:
            print("URLHandler: Unsupported URL host: \(host)")
            return false
        }
    }
    
    private func handleConfigUrl(url: URL) {
        print("URLHandler: Handling config URL: \(url)")
        
        // Ensure we're on the main thread for UI updates
        DispatchQueue.main.async {
            SystemConfig.Instance().loadFromUrl(url.absoluteString)
            
            // Navigate to home tab after processing config
            print("URLHandler: Posting navigateToHome notification")
            NotificationCenter.default.post(name: .navigateToHome, object: nil)
        }
    }
    
    private func handleSettingsUrl(url: URL) {
        print("URLHandler: Handling settings URL: \(url)")
        
        // Ensure we're on the main thread for UI updates
        DispatchQueue.main.async {
            SystemConfig.Instance().loadFromUrl(url.absoluteString)
            
            // Navigate to settings tab after processing settings
            print("URLHandler: Posting navigateToSettings notification")
            NotificationCenter.default.post(name: .navigateToSettings, object: nil)
        }
    }
    
    private func handleStudentUrl(url: URL) {
        print("URLHandler: Handling student URL: \(url)")
        
        // Ensure we're on the main thread for UI updates
        DispatchQueue.main.async {
            TrackingTargets.Instance().addToken(tokenUrl: url.absoluteString)
            
            // Navigate to home tab after processing student
            print("URLHandler: Posting navigateToHome notification")
            NotificationCenter.default.post(name: .navigateToHome, object: nil)
        }
    }
}

// Notification names for navigation
extension Notification.Name {
    static let navigateToHome = Notification.Name("navigateToHome")
    static let navigateToSettings = Notification.Name("navigateToSettings")
}