//
//  IntervalPromptView.swift
//  IOS
//
//  Created by Nikody Keating on 12/13/22.
//

import SwiftUI
import AVFoundation

struct IntervalPromptView: View {
    var _tracking: TrackingTargets;
    @State var intervalStr: String = TrackingTargets.Instance().intervalDurationStr
    @State var interval: Int = TrackingTargets.Instance().intervalDuration
    @State var durationType: String = TrackingTargets.Instance().intervalDurationType
    @State var displayTime: String = ""
    @State var backgroundColor: Color = Color.white
    @State var foregroundColor: Color = Color.black
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var largeView: Bool
    @State var playSound: Bool = false
    @State var vibrate: Bool = false
    
    var body: some View {
        VStack {
            if(largeView) {
                VStack {
                    if(_tracking.intervalStartTime == nil) {
                        HStack {
                            SizedText("Interval Duration: ", size: .label)
                            VStack {
                                TextField("Interval", text: self.$intervalStr)
                                    .frame(maxWidth: .infinity)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { obj in
                                        if let textField = obj.object as? UITextField {
                                            textField.selectedTextRange = textField.textRange(from: textField.beginningOfDocument, to: textField.endOfDocument)
                                        }
                                    }
                                Rectangle()
                                    .frame(height: 1)
                            }
                            Picker("", selection: self.$durationType) {
                                Text("sec").tag("sec")
                                Text("min").tag("min")
                            }
                        }
                        Toggle("Play Sound", isOn: $playSound)
                            .font(.system(size: _tracking.textSize))
                            .onChange(of: self.playSound) {
                                self._tracking.intervalSound = self.playSound;
                            }
                        Toggle("Interval: Vibrate", isOn: $vibrate)
                            .font(.system(size: _tracking.textSize))
                            .onChange(of: vibrate) {
                                self._tracking.intervalVibrate = vibrate
                            }
                        Button(action: {
                            startTimer()
                        }, label: {
                            Text("Start")
                            Image(systemName: "play.fill")
                        }).buttonStyle(.borderedProminent)
                    } else {
                        VStack {
                            HStack {
                                Spacer()
                                SizedText(self.displayTime, size: .title)
                                Spacer()
                            }
                            .foregroundColor(self.foregroundColor)
                            .onReceive(timer) { time in
                                handleIntervalUpdate()
                            }
                            
                            Button (action: {
                                stopTimer()
                            }, label: {
                                Text("Stop")
                                Image(systemName: "stop.fill")
                            }).buttonStyle(.borderedProminent)
                        }
                        .transition(.move(edge: .trailing))
                        .background(self.backgroundColor)
                    }
                }
            } else {
                VStack {
                    Divider()
                    if(_tracking.intervalStartTime == nil) {
                        HStack {
                            TextField("Interval", text: self.$intervalStr)
                                .frame(width: 60)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { obj in
                                    if let textField = obj.object as? UITextField {
                                        textField.selectedTextRange = textField.textRange(from: textField.beginningOfDocument, to: textField.endOfDocument)
                                    }
                                }
                            Picker("Duration Picker", selection: self.$durationType) {
                                Text("sec").tag("sec")
                                Text("min").tag("min")
                            }
                            Button(action: {
                                startTimer()
                            }, label: {
                                Text("Start")
                                Image(systemName: "play.fill")
                            })
                        }.padding(EdgeInsets(top: 0, leading: 5, bottom: 0, trailing: 5))
                    } else {
                        HStack {
                            Spacer()
                            Text(self.displayTime)
                            Button (action: {
                                stopTimer()
                            }, label: {
                                Text("Stop")
                                Image(systemName: "stop.fill")
                            })
                            Spacer()
                        }
                        .transition(.move(edge: .trailing))
                        .background(self.backgroundColor)
                        .foregroundColor(self.foregroundColor)
                        .onReceive(timer) { time in
                            handleIntervalUpdate()
                        }
                    }
                    Divider()
                }
            }
        }.onAppear {
            self.interval = self._tracking.intervalDuration
            self.intervalStr = "\(self._tracking.intervalDuration)"
            self.durationType = self._tracking.intervalDurationType
            self.playSound = self._tracking.intervalSound
            self.vibrate = self._tracking.intervalVibrate
        }
    }
    
    init(_ largeView: Bool = false) {
        self.largeView = largeView
        self._tracking = TrackingTargets.Instance()
    }
    
    func handleIntervalUpdate() {
        let distance: Int = Int(_tracking.intervalStartTime?.distance(to: .now) ?? 0);
        let interval = self.interval - (distance % self.interval);
        
        let seconds = interval % 60;
        let minutes = interval / 60;
        var leadingZero = "";
        if(seconds < 10) {
            leadingZero = "0";
        }
        
        self.displayTime = "\(minutes):\(leadingZero)\(seconds)";
        
        if(interval == self.interval) {
            self.backgroundColor = Color.blue;
            self.foregroundColor = Color.white;
            if(self._tracking.intervalSound) {
                print("Playing Sound")
                AudioServicesPlayAlertSound(SystemSoundID(1000)
                );
            }
            if(self._tracking.intervalVibrate) {
                print("Vibrating");
                let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
                impactHeavy.impactOccurred();
            }
        } else if(interval == self.interval - 1) {
            self.backgroundColor = Color.white
            self.foregroundColor = Color.black
        }  else if(interval == self.interval - 2) {
            self.backgroundColor = Color.blue
            self.foregroundColor = Color.white
        } else {
            self.backgroundColor = Color.white
            self.foregroundColor = Color.black
        }
    }
    
    func stopTimer() {
        withAnimation {
            _tracking.intervalStartTime = nil;
        }
    }
    func startTimer() {
        self.interval = Int(self.intervalStr) ?? 30
        self._tracking.intervalDuration = self.interval
        self._tracking.intervalDurationType = self.durationType
        if(self.durationType == "min") {
            self.interval *= 60;
        }
        withAnimation {
            _tracking.intervalStartTime = .now
        }
    }
}

struct IntervalPromptView_Previews: PreviewProvider {
    static var previews: some View {
        IntervalPromptView(true)
    }
}
