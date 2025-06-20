//
//  ActivityBehaviorTracked.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/4/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct ActivityBehaviorTracked: View {
    var behavior: IMttBehavior
    @ObservedObject var item: TrackedActivityBehavior
    
    var body: some View {
        HStack {
            SizedText("\(item.index)", size: .details)
            if(behavior.isDuration) {
                NavigationLink(destination: {
                    DurationPicker($item.duration)
                }, label: {
                    HStack {
                        Text(" D: ")
                        if(item.duration != 0) {
                            SizedText("\(String(format: "%.2f", Double(item.duration) / 60000.0)) min", size: .details)
                        } else {
                            Image(systemName: "xmark.circle").foregroundColor(.red).padding(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 55))
                        }
                    }
                }).padding(EdgeInsets(top: 0, leading: 25, bottom: 0, trailing: 0))
            }
            if(behavior.isAbc || behavior.isIntensity) {
                NavigationLink(destination: {
                    PostTrackWorkflow(behavior: behavior)
                }, label: {
                    Text(" Abc:")
                    if(item.a != "") {
                        Image(systemName: "checkmark")
                    } else {
                        Image(systemName: "xmark.circle").foregroundColor(.red)
                    }
                }).padding(EdgeInsets(top: 0, leading: 25, bottom: 0, trailing: 0))
            }
        }
    }
    init(behavior: IMttBehavior, tracking: TrackedActivityBehavior) {
        self.behavior = behavior
        self.item = tracking
    }
}

struct ActivityBehaviorTracked_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ActivityBehaviorTracked(behavior: GetBehavior(), tracking: TrackedActivityBehavior())
        }
    }
    
    static func GetBehavior() -> IMttBehavior {
        
        let retval = MttBehavior(behavior: TrackedBehavior(title: "Behavior Name", id: "123", isDuration: true, abc: true, order: 1), token: "token", studentName: "Fred", abc: AbcCollection(antecedents: ["A1", "A2"], consequences: ["C1", "C2"]))
        return retval
    }
}
