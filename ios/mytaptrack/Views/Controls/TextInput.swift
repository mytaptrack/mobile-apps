//
//  TextInput.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/28/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct TextInput: View {
    var label: String
    var text: Binding<String>
    var editable: Bool = true
    var password: Bool = false
    var capitalizeFirst: Bool = false
    
    var body: some View {
        HStack {
            SizedText(label, size: .label)
            SizedText(": ", size: .label)
            if(editable) {
                if(password == false) {
                    if(capitalizeFirst == false) {
                        TextField("", text: text).textInputAutocapitalization(.never)
                    } else {
                        TextField("", text: text)
                    }
                } else {
                    SecureField("", text: text)
                }
            } else {
                SizedText(text.wrappedValue, size: .details)
                Spacer()
            }
        }.background(content: {
            Color.white
        })
    }
    
    init(_ label: String, text: Binding<String>?, editable: Bool = true, isPassword: Bool = false, capitalizeFirst: Bool = false) {
        self.label = label
        self.editable = editable
        self.password = isPassword
        self.capitalizeFirst = capitalizeFirst
        
        if(text != nil) {
            self.text = text!
        } else {
            self.text = Binding(get: {
                return "This is text"
            }, set: { newValue in
                
            })
        }
    }
}

#Preview {
    TextInput("Input Label", text: nil, editable: false, isPassword: false)
}
