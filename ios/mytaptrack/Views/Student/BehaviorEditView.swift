//
//  BehaviorEditView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct BehaviorEditView: View {
    @ObservedObject var behavior: StudentConfigTrackable
    @State var saving: Bool = false
    var onDelete: () -> Void
    var onComplete: (_ behavior: StudentConfigTrackable) -> Void
    @Environment(\.dismiss) private var dismiss
    @State var showAlert: Bool = false
    var editable: Bool
    
    var body: some View {
        VStack {
            SizedText("Edit Behavior", size: .title)
                .navigationBarBackButtonHidden()
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button {
                            onComplete(behavior)
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: "chevron.backward")
                                Text("Back")
                            }
                        }
                    }
                }
            
            VStack {
                Divider()
                TextInput("Behavior Name", text: $behavior.name, editable: editable)
                Divider()
                TextInput("Description", text: $behavior.desc, editable: editable)
                Divider()
                Toggle("Duration", systemImage: "timer", isOn: $behavior.isDuration).disabled(!editable)
                Divider()
                
                if(self.behavior.isDuration) {
                    Toggle("Daytime Tracking", systemImage: "timer", isOn: $behavior.daytime).disabled(!editable)
                }
            }
            Spacer()
            if(editable) {
                Button(role: .destructive, action: {
                    showAlert = true
                }, label: {
                    Label("Delete Behavior", systemImage: "trash")
                })
                .alert(isPresented: $showAlert) {
                    Alert(
                        title: Text("Are you sure?"),
                        primaryButton: .destructive(Text("Yes")) {
                            onDelete()
                            dismiss()
                            
                        },
                        secondaryButton: .cancel()
                    )
                }
            }
        }.padding()
    }
    
    init(_ behavior: StudentConfigTrackable, editable: Bool, onDelete: @escaping () -> Void, onComplete: @escaping (_ behavior: StudentConfigTrackable) -> Void) {
        self.behavior = behavior
        self.onDelete = onDelete
        self.onComplete = onComplete
        self.editable = editable
    }
}

struct BehaviorEditView_Previews: PreviewProvider {
    static var behavior = StudentConfigTrackable.Empty(order: 1)
    static var previews: some View {
        BehaviorEditView(behavior, editable: true, onDelete: { }, onComplete: { b in })
    }
    
    init() {
    }
}
