//
//  SelectionList.swift
//  mytaptrack
//
//  Created by Nikody Keating on 8/11/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI
import AudioToolbox

struct SelectionList: View {
    @State var value: String = ""
    @State var valueOther: String = ""
    var options: [String]
    var selectionMade: (_ val: String) -> Void
    
    var body: some View {
        VStack {
            ScrollView {
                ForEach(self.options, id: \.self) { i in
                    Divider()
                    Button {
                        AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate));
                        withAnimation {
                            value = i
                            valueOther = ""
                            selectionMade(value)
                        }
                    } label: {
                        HStack {
                            if(self.value == i) {
                                Image(systemName: "chevron.right")
                                    .transition(.scale)
                            } else {
                                Text("").frame(width: 12)
                            }
                            Text(i)
                                .font(.system(size: 20))
                                .allowsHitTesting(false)
                            Spacer()
                                .allowsHitTesting(false)
                        }.frame(width: .infinity, height: 30)
                    }
                }
            }
            TextField("Other", text: self.$valueOther)
                .keyboardType(.asciiCapable)
                .submitLabel(.send)
                .padding()
                .border(.gray)
                .onChange(of: valueOther) {
                    print("Setting antecedent");
                    withAnimation {
                        if(valueOther != "" || value.count == 1) {
                            value = valueOther
                            selectionMade(value)
                        }
                    }
                }
                .onTapGesture {
                    value = ""
                    selectionMade(value)
                }
        }
    }
    
    init(_ options: [String], _ selectionMade: @escaping (_ val: String) -> Void) {
        self.selectionMade = selectionMade
        self.options = options
    }
}

#Preview {
    var ants: [String] = []
    for i in 0...30 {
        ants.append("A\(i)")
    }
    return SelectionList(ants, { val in })
}
