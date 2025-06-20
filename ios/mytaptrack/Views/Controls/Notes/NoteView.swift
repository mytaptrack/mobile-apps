//
//  NoteView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/18/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct NoteView: View {
    var message: QLStudentNote
    @State var sending: Bool
    
    var body: some View {
        VStack {
            if(message.source != nil) {
                HStack {
                    Text(message.source!.name)
                        .foregroundColor(.gray)
                        .fontWeight(.bold)
                    Spacer()
                    Text(Date(timeIntervalSince1970: Double(message.dateEpoc) / 1000.0).formatted())
                        .foregroundColor(.gray)
                }.frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/, alignment: .leading)
                    .padding(EdgeInsets(top: 5, leading: 5, bottom: 1, trailing: 5))
            }
            HStack {
                Text(message.note)
                    .foregroundColor(.white)
                    .frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/, alignment: .leading)
                    .padding(EdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 10))
                Spacer()
                if(sending) {
                    ProgressView()
                        .padding(EdgeInsets(top: 5, leading: 2, bottom: 5, trailing: 10))
                }
            }.background {
                if(sending) {
                    Color.init(hue: 0.01, saturation: 0.01, brightness: 0.80)
                } else {
                    Color.blue
                }
            }
            .cornerRadius(15.0)
            
        }.padding()
    }
    
    init(message: QLStudentNote, sending: Bool = false) {
        self.message = message
        self.sending = sending
    }
}

struct NoteView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        VStack {
            NoteView(message: QLStudentNote(studentId: "123", product: "behavior", noteDate: 123, noteId: "123", dateEpoc: 123, note: "This is a note", source: QLStudentNoteSource(id: "123", name: "Parent Tester", type: .user)), sending: true)
        }
    }
}
