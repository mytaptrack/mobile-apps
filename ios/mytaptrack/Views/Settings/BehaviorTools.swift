//
//  BehaviorTools.swift
//  mytaptrack
//
//  Created by Nikody Keating on 4/21/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct BehaviorTools: View {
    @ObservedObject
    var tracking: TrackingTargets;
    
    @State var intervalPrompt: Bool
    @State var intervalSound: Bool
    @State var intervalVibrate: Bool
    @State var realTimeTracking: Bool

    var body: some View {
        VStack {
            SizedText("Tracking & Tools", size: .title)
            Toggle("Real-Time Tracking", isOn: $realTimeTracking)
                .font(.system(size: tracking.textSize))
                .onChange(of: realTimeTracking) {
                    tracking.realTimeTracking = realTimeTracking
                }
            Toggle("Interval Prompt", isOn: self.$intervalPrompt)
                .font(.system(size: tracking.textSize))
                .onChange(of: self.intervalPrompt) {
                    print("Interval prompt toggled \(intervalPrompt)");
                    self.tracking.intervalPrompt = intervalPrompt;
                }
            if(self.intervalPrompt) {
                Toggle("Interval: Play Sound", isOn: self.$intervalSound)
                    .font(.system(size: tracking.textSize))
                    .onChange(of: self.intervalSound) {
                        self.tracking.intervalSound = intervalSound;
                    }
                Toggle("Interval: Vibrate", isOn: self.$intervalVibrate)
                    .font(.system(size: tracking.textSize))
                    .onChange(of: self.intervalVibrate) {
                        self.tracking.intervalVibrate = intervalVibrate;
                    }
            }
            
            Spacer()
        }
    }
    
    init() {
        let tracking = TrackingTargets.Instance()
        self.tracking = tracking
        self.intervalPrompt = tracking.intervalPrompt
        self.intervalSound = tracking.intervalSound
        self.intervalVibrate = tracking.intervalVibrate
        self.realTimeTracking = tracking.realTimeTracking
    }
}

struct BehaviorToolsView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        BehaviorTools()
    }
}

