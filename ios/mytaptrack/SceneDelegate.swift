//
//  SceneDelegate.swift
//  IOS
//
//  Created by Nikody Keating on 12/17/22.
//

import Foundation
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var pendingURLs: [URL] = []

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let _ = (scene as? UIWindowScene) else { return }
        
        print("SceneDelegate: scene(_:willConnectTo:options:) called")
        print("SceneDelegate: Scene activation state: \(scene.activationState.rawValue)")
        
        // Handle URL opening if app was launched with a URL
        if !connectionOptions.urlContexts.isEmpty {
            print("SceneDelegate: Found URL contexts during app launch: \(connectionOptions.urlContexts)")
            for urlContext in connectionOptions.urlContexts {
                print("SceneDelegate: Processing URL context: \(urlContext.url)")
                print("SceneDelegate: URL scheme: \(urlContext.url.scheme ?? "nil")")
                print("SceneDelegate: URL host: \(urlContext.url.host ?? "nil")")
                let result = URLHandler.shared.handleURL(urlContext.url)
                print("SceneDelegate: URL handling result: \(result)")
            }
        } else {
            print("SceneDelegate: No URL contexts found during app launch")
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not neccessarily discarded (see `application:didDiscardSceneSessions` instead).
        print("SceneDelegate: sceneDidDisconnect called")
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
        print("SceneDelegate: sceneDidBecomeActive called")
        print("SceneDelegate: Scene activation state: \(scene.activationState.rawValue)")
        
        // Process any pending URLs that were received while the app was backgrounded
        if !pendingURLs.isEmpty {
            print("SceneDelegate: Processing \(pendingURLs.count) pending URLs")
            for url in pendingURLs {
                print("SceneDelegate: Processing pending URL: \(url)")
                print("SceneDelegate: Pending URL scheme: \(url.scheme ?? "nil")")
                print("SceneDelegate: Pending URL host: \(url.host ?? "nil")")
                let result = URLHandler.shared.handleURL(url)
                print("SceneDelegate: Pending URL handling result: \(result)")
            }
            pendingURLs.removeAll()
        } else {
            print("SceneDelegate: No pending URLs to process")
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
        print("SceneDelegate: sceneWillResignActive called")
        print("SceneDelegate: Scene activation state: \(scene.activationState.rawValue)")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
        print("SceneDelegate: sceneWillEnterForeground called")
        print("SceneDelegate: Scene activation state: \(scene.activationState.rawValue)")
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
        print("SceneDelegate: sceneDidEnterBackground called")
        print("SceneDelegate: Scene activation state: \(scene.activationState.rawValue)")
    }
    
    // MARK: - URL Handling
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        print("SceneDelegate: scene(_:openURLContexts:) called")
        print("SceneDelegate: Scene activation state: \(scene.activationState.rawValue)")
        
        // Handle URL opening when app is already running
        if URLContexts.isEmpty {
            print("SceneDelegate: No URL contexts provided")
            return
        }
        
        print("SceneDelegate: Found \(URLContexts.count) URL contexts: \(URLContexts)")
        
        for urlContext in URLContexts {
            print("SceneDelegate: Processing URL context: \(urlContext.url)")
            print("SceneDelegate: URL scheme: \(urlContext.url.scheme ?? "nil")")
            print("SceneDelegate: URL host: \(urlContext.url.host ?? "nil")")
            print("SceneDelegate: URL absoluteString: \(urlContext.url.absoluteString)")
            
            // Check if the scene is active/foreground
            if scene.activationState == .foregroundActive {
                // App is active, process URL immediately
                print("SceneDelegate: App is active, processing URL immediately")
                let result = URLHandler.shared.handleURL(urlContext.url)
                print("SceneDelegate: URL handling result (immediate): \(result)")
            } else {
                // App is not active, queue URL for later processing
                print("SceneDelegate: App not active (state: \(scene.activationState.rawValue)), queuing URL for later processing")
                pendingURLs.append(urlContext.url)
                print("SceneDelegate: Queued URL: \(urlContext.url)")
                print("SceneDelegate: Total pending URLs: \(pendingURLs.count)")
            }
        }
    }
}