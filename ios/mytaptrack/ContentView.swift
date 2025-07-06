//
//  ContentView.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject var _api: DataSendManager;
    @ObservedObject var tracking: TrackingTargets;
    
    @State var tabSelection: Int = 0;
    @State var angle: Double = 0.0;
    @Environment(\.scenePhase) private var phase;
    @State var inBackground: Bool = false;
    
    var foreverAnimation: Animation {
        Animation.linear(duration: 0.5)
                .repeatForever(autoreverses: false)
        }
    
    var body: some View {
        VStack {
            if(self.tracking.loaded && !inBackground) {
                TabView(selection: $tabSelection) {
                    HomeView()
                        .tabItem {
                            Label("Home", systemImage: "house")
                        }
                        .tag(0)
                    SentView()
                        .tabItem {
                            Label("Sent", systemImage: "mail.stack")
                        }
                        .badge(self._api.pendingCount)
                        .tag(1)
                    SettingsView()
                        .tabItem {
                            Label("Settings", systemImage: "gear")
                        }
                        .tag(2)
                }
            } else {
                VStack {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .padding()
                    if(!self.tracking.loaded) {
                        ProgressView()
                    }
                }
            }
        }
        .onChange(of: phase) {
            print("ContentView: Scene phase changed to: \(phase)")
            switch(phase) {
            case .background:
                print("ContentView: App entering background")
                self.inBackground = true
                break
            case .inactive:
                print("ContentView: App becoming inactive")
                self.inBackground = true
                break
            case .active:
                print("ContentView: App becoming active")
                self.inBackground = false
                break
            @unknown default:
                print("ContentView: Unknown scene phase: \(phase)")
                break
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToHome)) { _ in
            print("ContentView: Received navigateToHome notification")
            print("ContentView: Current tab selection: \(tabSelection)")
            tabSelection = 0
            print("ContentView: Changed tab selection to: \(tabSelection)")
        }
        .onReceive(NotificationCenter.default.publisher(for: .navigateToSettings)) { _ in
            print("ContentView: Received navigateToSettings notification")
            print("ContentView: Current tab selection: \(tabSelection)")
            tabSelection = 2
            print("ContentView: Changed tab selection to: \(tabSelection)")
        }
        .onOpenURL { incomingUrl in
            self.handleIncomingURL(incomingUrl)
        }
    }
    
    /// Handles the incoming URL and performs validations before acknowledging.
    private func handleIncomingURL(_ url: URL) {
        print("Incoming URL: " + url.absoluteString)
        let result = URLHandler.shared.handleURL(url)
        print("AppDelegate: URL handling result: \(result)")
    }
    
    init(_ loaded: Bool = false) {
        let tracking = TrackingTargets.Instance()
        self.tracking = tracking
        self._api = DataSendManager.instance

        if(loaded) {
            self.tracking.loaded = loaded
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    
    static var previews: some View {
        ContentView(true)
    }
}
