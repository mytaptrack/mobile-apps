//
//  DurationPicker.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/4/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct DurationPicker: View {
    @State var hours: Int
    @State var minutes: Int
    @State var seconds: Int
    
    @State var millis: Binding<Int>
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            HStack {
                VStack {
                    Text("Hours")
                    Picker("", selection: $hours){
                        ForEach(0..<24, id: \.self) { i in
                            Text("\(i)").tag(i)
                        }
                    }.pickerStyle(WheelPickerStyle())
                }
                Text(":").padding(EdgeInsets(top: 25, leading: 0, bottom: 0, trailing: 0))
                VStack {
                    Text("Minutes")
                    Picker("", selection: $minutes){
                        ForEach(0..<60, id: \.self) { i in
                            Text("\(i)").tag(i)
                        }
                    }.pickerStyle(WheelPickerStyle())
                }
                Text(":").padding(EdgeInsets(top: 25, leading: 0, bottom: 0, trailing: 0))
                VStack {
                    Text("Seconds")
                    Picker("", selection: $seconds){
                        ForEach(0..<60, id: \.self) { i in
                            Text("\(i)").tag(i)
                        }
                    }.pickerStyle(WheelPickerStyle())
                }
            }
            HStack {
                Spacer()
                Button(action: {
                    var val = Int(hours * 60 * 60 * 1000)
                    val += (minutes * 60 * 1000)
                    val += (seconds * 1000)
                    millis.wrappedValue = val
                    dismiss()
                }, label: {
                    Text("Select")
                })
                Spacer()
                Button(role: .destructive, action: {
                    dismiss()
                }, label: {
                    Text("Cancel")
                })
                Spacer()
            }
        }
    }
    
    init(_ millis: Binding<Int>) {
        hours = Int(millis.wrappedValue / 1000 / 60 / 60)
        minutes = Int((millis.wrappedValue / 1000 / 60) % 60)
        seconds = Int((millis.wrappedValue / 1000) % 60)
        self.millis = millis
    }
}


struct DurationPicker_Previews: PreviewProvider {
    @State static var millis = 5 * 60 * 60 * 1000
    static var previews: some View {
        DurationPicker($millis)
    }
}
