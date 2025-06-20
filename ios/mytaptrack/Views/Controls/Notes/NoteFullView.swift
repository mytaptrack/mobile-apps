//
//  NoteFullView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/18/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct NoteFullView: View {
    var _tracking: TrackingTargets
    var _student: MttTarget?
    
    @State var date: Date
    @State var messages: [QLStudentNote]
    
    var body: some View {
        VStack {
            Text("Messages and Notes")
                .font(.system(size: 25))
            DatePicker(selection: $date, displayedComponents: .date, label: {
                Text("Texts For Date")
            })
            ScrollView {
                VStack {
                    ForEach(messages, id: \.noteId) { item in
                        NoteView(message: item)
                    }
                }
            }
            NoteInputView(allowTextNav: false)
        }.padding()
    }
    
    init(_ debug: Bool? = false) {
        _tracking = TrackingTargets.Instance()
        _student = _tracking.selected
        date = Date.now
        
        if(debug == true) {
            self.messages = [QLStudentNote(studentId: "123", product: "behavior", noteDate: 1718323200000, noteId: "123", dateEpoc: 1718323200000, note: "This is some text", source: QLStudentNoteSource(id: "123", name: "Parent Tester", type: .user))]
        } else {
            self.messages = []
        }
    }
}

struct NoteFullView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        NoteFullView(true)
    }
}
