//
//  ActivityTimeRangeSelector.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/5/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct ActivityTimeRangeSelector: View {
    @State var schedules: [ActivityGroup]
    @State var selectedSchedule: ActivityGroup?
    @State var selectedActivity: Activity?
    
    var body: some View {
        VStack {
            SizedText("Select Activity", size: .title)
            Form {
                Picker(selection: $selectedSchedule, label: Text("Schedule")) {
                    ForEach(schedules) { s in
                        Text(s.details.name).tag(s)
                    }
                }
                if(selectedSchedule != nil) {
                    Picker(selection: $selectedActivity, label: Text("Activity")) {
                        ForEach(selectedSchedule!.details.activities, id: \.id) { s in
                            Text(s.title).tag(s)
                        }
                    }
                }
            }
        }
    }
    
    init(target: MttTarget) {
        selectedSchedule = target.selectedSchedule
        schedules = target.schedules
        selectedActivity = nil
        print("Schedule Count \(schedules.count)")
    }
}

struct ActivityTimeRangeSelector_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ActivityTimeRangeSelector(target: TrackingTargets.Instance().items[0])
        }
    }
}
