//
//  ActivityTracking.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/4/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct ActivityTracking: View {
    @ObservedObject var target: MttTarget;
    @State var activity: Activity = Activity(startTime: "9:00 AM", endTime: "10:00 AM", title: "Reading")
    
    var body: some View {
        VStack {
            NavigationLink(destination: {
                ActivityTimeRangeSelector(target: target)
            }, label: {
                HStack {
                    SizedText("\(activity.title) - \(activity.startTime) - \(activity.endTime) ", size: .subtitle)
                    Image(systemName: "chevron.right")
                }
            })
            ScrollView {
                VStack {
                    ForEach(target.behaviors, id: \.order) { behavior in
                        ActivityBehavior(behavior: behavior).padding(EdgeInsets(top: 3, leading: 0, bottom: 3, trailing: 0))
                        Divider()
                    }
                    Spacer()
                }.padding()
            }
            Button(action: {
                
            }, label: {
                Text("Submit")
            })
        }
    }
    
    init(target: MttTarget) {
        self.target = target
    }
}

struct ActivityTracking_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ActivityTracking(target: GetTarget())
        }
    }
    
    static func GetTarget() -> MttTarget {
        let targets: TrackingTargets = TrackingTargets.Instance()
        _ = targets.loadDemo()
        return targets.items[0]
    }
}
