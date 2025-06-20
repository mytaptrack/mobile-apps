//
//  NoteShortView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/20/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct NoteShortView: View {
    var allowFullNotes: Bool
    var navigateToFullView: () -> Void
    @State @ObservedObject var sendingMessage: IMessageQueueItem
    
    var body: some View {
        if(!self.sendingMessage.sent && self.sendingMessage.note != nil) {
            NoteView(message: self.sendingMessage.note!, sending: !self.sendingMessage.sent)
        }

        NoteInputView(allowTextNav: false, navigate: {
            self.navigateToFullView()
        }, onSent: { item in
            sendingMessage = item
        }).padding(.horizontal)
    }
    
    init(_ student: MttTarget?, _ navigateToFull: @escaping () -> Void) {
        navigateToFullView = navigateToFull
        allowFullNotes = student?.userStudent ?? false
        sendingMessage = IMessageQueueItem(date: "", deviceId: "", timezone: "")
        sendingMessage.sent = false
    }
}

struct NoteShortView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var c = TrackingTargets.Instance().selected
    static var previews: some View {
        VStack {
            NoteShortView(c) {
                
            }
        }
    }
}
