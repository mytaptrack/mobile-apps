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
                TabView() {
                    HomeView()
                        .tabItem {
                            Label("Home", systemImage: "house")
                        };
                    SentView()
                        .tabItem {
                            Label("Sent", systemImage: "mail.stack")
                        }
                        .badge(self._api.pendingCount)
                    SettingsView()
                        .tabItem {
                            Label("Settings", systemImage: "gear")
                        }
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
        }.onChange(of: phase) {
            print(phase)
            switch(phase) {
            case .background:
                self.inBackground = true
                break
            case .inactive:
                self.inBackground = true
                break
            default:
                self.inBackground = false
                break
            }
        }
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
