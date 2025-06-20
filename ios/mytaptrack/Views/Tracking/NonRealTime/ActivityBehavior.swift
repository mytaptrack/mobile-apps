//
//  ActivityBehavior.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/4/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

class TrackedActivityBehavior: ObservableObject {
    var index: Int = 0
    @Published
    var duration: Int = 0
    @Published
    var durationType: String = "min"
    @Published
    var a: String = ""
    @Published
    var c: String = ""
}

struct ActivityBehavior: View {
    var behavior: IMttBehavior
    @State var trackedItems: [TrackedActivityBehavior] = []
    @State var onIndex = 1
    
    var body: some View {
        VStack {
            HStack {
                SizedText(behavior.title, size: .label)
                Spacer()
                Image(systemName: "plus")
            }.onTapGesture {
                let item = TrackedActivityBehavior()
                item.index = onIndex
                trackedItems.append(item)
                onIndex += 1
            }
            VStack {
                ForEach(trackedItems, id: \.index) { item in
                    HStack {
                        ActivityBehaviorTracked(behavior: behavior, tracking: item).padding(EdgeInsets(top: 5, leading: 0, bottom: 0, trailing: 0))
                        
                        Button(action: {
                            let rmi = trackedItems.firstIndex { t in
                                return t.index == item.index
                            }
                            if(rmi != nil) {
                                trackedItems.remove(at: rmi!)
                                var index = 1
                                trackedItems.forEach { t in
                                    t.index = index
                                    index += 1
                                }
                                onIndex = index
                            }
                        }, label: {
                            Image(systemName: "trash").padding(EdgeInsets(top: 0, leading: 25, bottom: 0, trailing: 0))
                        })
                    }
                }
            }
        }.padding(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
    }
    
    init(behavior: IMttBehavior) {
        self.behavior = behavior
    }
}

struct ActivityBehavior_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ActivityBehavior(behavior: GetBehavior())
        }
    }
    
    static func GetBehavior() -> IMttBehavior {
        
        let retval = MttBehavior(behavior: TrackedBehavior(title: "Behavior Name", id: "123", isDuration: true, abc: true, order: 1), token: "token", studentName: "Fred", abc: AbcCollection(antecedents: ["A1", "A2"], consequences: ["C1", "C2"]))
        return retval
    }
}
