//
//  NoteChatView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/17/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct NoteInputView: View {
    @ObservedObject var _tracking: TrackingTargets;
    @FocusState private var textIsFocused: Bool
    @State var _notes: String = "";
    var allowTextNav: Bool
    var navigate: () -> Void
    var onSent: (_ item: IMessageQueueItem) -> Void
    
    var body: some View {
        VStack {
            HStack {
                TextField("Notes", text: self.$_notes)
                    .keyboardType(.asciiCapable)
                    .submitLabel(.send)
                    .padding()
                    .focused($textIsFocused)
                    .onSubmit {
                        print("Sending notes");
                        self.sendNote()
                    }
                if(true) {
                    Image(systemName: "arrow.up.circle")
                        .font(.system(size: 24))
                        .foregroundColor((self._notes.count > 0) ? .blue : .gray)
                        .onTapGesture {
                            self.sendNote()
                        }
                }
                if(self.allowTextNav) {
                    Button(action: {
                        self.navigate()
                    }, label: {
                        Image(systemName: "chevron.right")
                    }).padding()
                }
            }
        }.frame(alignment: .bottom)
    }
    
    func sendNote() {
        let dateEpoc = Int64(Date.now.timeIntervalSince1970 * 1000)
        let queueItem = self._tracking.selected?.sendNotes(notes: QLStudentNote(studentId: self._tracking.selected?.token ?? "", product: "behavior", noteDate: dateEpoc, noteId: UUID().uuidString, dateEpoc: dateEpoc, note: self._notes))
        self._notes = ""
        self.textIsFocused = false
        if(queueItem != nil) {
            self.onSent(queueItem!)
        }
    }
    
    init(allowTextNav: Bool = true, navigate: @escaping () -> Void = {}, onSent: @escaping (_ item: IMessageQueueItem) -> Void = { item in }) {
        self._tracking = TrackingTargets.Instance()
        self.allowTextNav = allowTextNav
        self.navigate = navigate
        self.onSent = onSent
    }
}

struct NoteInputView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        NoteInputView(allowTextNav: false, navigate: {
          print("Navigate triggered")
        }, onSent: { item in
            print(item.date)
        })
    }
}
