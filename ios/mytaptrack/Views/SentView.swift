//
//  SentView.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

struct SentView: View {
    @ObservedObject var tracking: TrackingTargets
    @ObservedObject var _api: DataSendManager
    var body: some View {
        VStack {
            NavigationStack {
                VStack {
                    Image("Logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200)
                    
                    HStack {
                        if(_api.pendingCount > 0) {
                            Text("Messages being sent to mytaptrack \(self._api.pendingCount)");
                        } else {
                            Text(" ")
                        }
                    }
                    
                    if(tracking.sentEvents.count > 0) {
                        VStack {
                            List(tracking.sentEvents, id: \.date) { i in
                                NavigationLink(destination: {
                                    SentDetails(i)
                                }, label: {
                                    SentItemSummary(message: i)
                                })
                            }.scrollContentBackground(.hidden)
                                .refreshable {
                                    tracking.cleanUpEvents()
                                }
                        }
                    } else {
                        Text("No messages have been sent recently")
                        Spacer()
                    }
                }.onAppear {
                    tracking.cleanUpEvents()
                    
                }
            }
        }
    }
    init(debug: Bool = false) {
        print("Loading sent view");
        tracking = TrackingTargets.Instance()
        _api = DataSendManager.instance
    }
}

struct SentView_Previews: PreviewProvider {
    static var debug: Bool {
        get {
            _ = TrackingTargets.Instance().loadDemo()
            return true
        }
    }
    static var previews: some View {
        SentView(debug: debug)
    }
}
