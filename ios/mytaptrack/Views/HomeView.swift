//
//  Home.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var _tracking: TrackingTargets
    @ObservedObject var _api: ApiClient
    @ObservedObject var _dsm: DataSendManager = DataSendManager.instance
    @State var _intervalPrompt: Bool = false
    @State var _showTools: Bool
    @State var _showQRScanner: Bool = false
    
    var body: some View {
        HStack {
            NavigationStack {
                TrackingComponent()
            }
            if(_showTools && UIDevice.current.userInterfaceIdiom == .pad) {
                NavigationStack {
                    List {
                        Section(content: {
                            Toggle(isOn: $_intervalPrompt) {
                                Text("Interval Prompt")
                            }.onChange(of: _intervalPrompt) {
                                _tracking.intervalPrompt = _intervalPrompt
                            }
                            if(_intervalPrompt) {
                                IntervalPromptView(true)
                            }
                        }, header: {
                            Text("Interval Tracking Tool")
                        })
                        
                        Section("Recently Tracked") {
                            SentList(forSelected: true)
                        }
                    }
                }
            }
        }
        .sheet(isPresented: $_showQRScanner) {
            SettingsQRScanView()
        }
        .onAppear {
            print("Showing home");
            self.__intervalPrompt.wrappedValue = self._tracking.intervalPrompt
            evaluateOrientation()
            checkEndpointConfiguration()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification), perform: { _ in
            self.evaluateOrientation()
        })
    }
    
    init() {
        self._tracking = TrackingTargets.Instance()
        self._api = ApiClient.Instance()
        self._showTools = false
        self.evaluateOrientation()
    }
    
    func evaluateOrientation() {
        if(UIDevice.current.userInterfaceIdiom == .pad) {
            self._showTools = UIDevice.current.orientation.isLandscape
        }
    }
    
    func checkEndpointConfiguration() {
        if(!isEndpointSet()) {
            _showQRScanner = true
        }
    }
}

struct Home_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo();
    
    static var previews: some View {
        HomeView()
    }
}