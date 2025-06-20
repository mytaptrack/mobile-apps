//
//  SentList.swift
//  mytaptrack
//
//  Created by Nikody Keating on 10/30/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct SentList: View {
    @ObservedObject var _tracking: TrackingTargets = TrackingTargets.Instance()
    @ObservedObject var _dsm: DataSendManager = DataSendManager.instance
    @State var studentId: String?
    @State var forSelected: Bool
    @State var height: Int = 30
    
    var body: some View {
        VStack {
            if(_dsm.sentMessages.count > 0) {
                ForEach(_tracking.sentEvents, content: { i in
                    if(studentId == nil || i.item.studentId == studentId) {
                        NavigationLink(destination: {
                            SentDetails(i)
                        }, label: {
                            SentItemSummary(message: i)
                        })
                    }
                })
            } else {
                Text("No messages have been sent recently")
            }
        }.onChange(of: _dsm.pendingCount) {
            _tracking.cleanUpEvents()
            calcHeight()
        }.onChange(of: _tracking.selected) {
            if(forSelected && _tracking.selected != nil) {
                studentId = self._tracking.selected!.token
            }
            calcHeight()
        }
    }
    
    init(forSelected: Bool = false) {
        self.studentId = nil
        self.forSelected = forSelected
        
        if(forSelected && _tracking.selected != nil) {
            self.studentId = _tracking.selected!.token
        }
    }
    
    func calcHeight() {
        height = (_tracking.sentEvents.filter({ message in
            return message.item.studentId == studentId || studentId == nil
        }).count * 40) + 60
        
        if(height < 30) {
            height = 30
        }
    }
}

#Preview {
    var b = TrackingTargets.Instance().loadDemo()
    
    SentList()
}
