//
//  BehaviorView.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI
import AudioToolbox

struct RealTimeBehaviorView: View, Identifiable {
    var id: ObjectIdentifier
    
    var _behavior: IMttBehavior;
    @ObservedObject var tracking = TrackingTargets.Instance()
    @State var processing = false
    @State var showAbc: (_ behavior: IMttBehavior) -> Void
    
    var foreverAnimation: Animation {
        Animation.linear(duration: 0.5)
                .repeatForever(autoreverses: false)
        }
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(self._behavior.title)
                .font(.system(size: tracking.textSize))
            Spacer()
            if(self.processing == false) {
                if(self._behavior.isAbc) {
                    VStack {
                        if(self._behavior.isDuration) {
                            if(self._behavior.durationOn) {
                                Image(systemName: "stop.fill")
                                    .imageScale(.medium)
                            } else {
                                Image(systemName: "play.fill")
                                    .imageScale(.medium)
                            }
                        } else {
                            Image(systemName: "bolt.fill")
                                .imageScale(.medium)
                        }
                        
                        Text("abc")
                            .font(.system(size: tracking.textSize * 0.75))
                    }
                    if(_behavior.isIntensity) {
                        Image(systemName: "tornado")
                    }
                } else {
                    if(self._behavior.isDuration) {
                        if(self._behavior.durationOn) {
                            Image(systemName: "stop.fill")
                                .imageScale(.large)
                        } else {
                            Image(systemName: "play.fill")
                                .imageScale(.large)
                        }
                    } else {
                        Image(systemName: "bolt.fill")
                            .imageScale(.large)
                    }
                    
                    if(_behavior.isIntensity) {
                        Image(systemName: "tornado")
                            .imageScale(.large)
                    }
                }
            } else {
                ProgressView()
            }
        }
        .padding(EdgeInsets(top: tracking.textSize * 0.1, leading: 15, bottom: 0, trailing: 15))
        .contentShape(Rectangle())
        .onTapGesture {
            Task {
                await self.processTap()
            }
        }
        .scrollContentBackground(.hidden)
    }
    
    public init(behavior: IMttBehavior, showAbc: @escaping (_ behavior: IMttBehavior) -> Void) {
        self._behavior = behavior;
        self.id = ObjectIdentifier(behavior)
        self.showAbc = showAbc
    }
    
    func processTap() async {
        self.processing = true;
        if(await self._behavior.click()) {
            AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
            self.showAbc(_behavior)
            self.processing = false
        } else {
            AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.processing = false
            }
        }
    }
    
}

struct RealTimeBehaviorView_Previews: PreviewProvider {
    static var previews: some View {
        RealTimeBehaviorView(behavior: MttBehavior(behavior: TrackedBehavior(title: "Title", id: "123", isDuration: false, durationOn: false, track: true, abc: true, order: 1, managed: false), token: "token", studentName: "Student Name", abc: AbcCollection(name: "Test", tags: [], antecedents: ["A1"], consequences: ["C1"], overwrite: true))) { b in }
    }
}
