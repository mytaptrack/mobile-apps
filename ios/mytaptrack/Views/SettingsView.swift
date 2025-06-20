//
//  SettingsView.swift
//  IOS
//
//  Created by Nikody Keating on 12/12/22.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject
    var tracking: TrackingTargets;
    @State var intervalPrompt: Bool;
    @State var intervalSound: Bool;
    @State var intervalVibrate: Bool;
    @State var qrScan: Bool = false;
    @State var studentSettingsActive: Bool = false
    @State var studentData: MttTarget? = nil
    
    var body: some View {
        NavigationStack {
            VStack {
                if(!self.qrScan) {
                    VStack {
                        Text("Settings")
                            .font(.system(size: 30))
                        HStack {
                            Text("Text Size:").font(.system(size: 20))
                            Spacer()
                            Button(action: {
                                self.tracking.textSize = 15
                            }) {
                                Image(systemName: "textformat.size.smaller").font(.system(size: 25))
                            }.padding(.trailing, 15).underline(self.tracking.textSize == 15).bold(self.tracking.textSize == 15)
                            Button(action: { self.tracking.textSize = 25 }) {
                                Image(systemName: "textformat").font(.system(size: 25))
                            }.padding(.trailing, 15).underline(self.tracking.textSize == 25).bold(self.tracking.textSize == 25)
                            Button(action: { self.tracking.textSize = 35 }) {
                                Image(systemName: "textformat.size.larger").font(.system(size: 25))
                            }.underline(self.tracking.textSize == 35).bold(self.tracking.textSize == 35)
                        }.padding(.top, 10).padding(.bottom, 10)
                        
                        Divider()
                        
                        NavigationLink {
                            UserView()
                        } label: {
                            HStack {
                                Text("User and app info")
                                    .font(.system(size: self.tracking.textSize))
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                        Divider()
                        
                        NavigationLink {
                            BehaviorTools()
                        } label: {
                            HStack {
                                Text("Tracking & Tools")
                                    .font(.system(size: self.tracking.textSize))
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                        
                        Divider()
                        NavigationLink {
                            SettingsQRScanView()
                        } label: {
                            HStack {
                                Text("System Settings")
                                    .font(.system(size: self.tracking.textSize))
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                        }
                        Divider()
                        
                        
                        Text("Students:")
                            .font(.system(size: 28))
                    
                        StudentListView { student in
                            self.studentData = student
                            self.studentSettingsActive = true
                        }
                        
                        .navigationDestination(for: MttTarget.self, destination: { target in
                            StudentEditView(studentData: target)
                        })
                        .navigationDestination(isPresented: $studentSettingsActive) {
                            StudentEditView(studentData: studentData)
                        }
                        
                        Text("Scan QR Code")
                            .font(.system(size: 28))
                            .foregroundColor(.blue).frame(maxWidth: .infinity, alignment: .center)
                            .onTapGesture {
                                withAnimation {
                                    self.qrScan = true;
                                }
                            }
                        
                        if(!tracking.user.loggingIn) {
                            Text("or")
                            NavigationLink {
                                SignIn()
                            } label: {
                                Text("Sign In")
                                    .font(.system(size: 26))
                            }
                        }
                    }.transition(.move(edge: .top))
                } else {
                    VStack {
                        QrCodeView(onComplete: {
                            withAnimation {
                                self.qrScan = false;
                            }
                        })
                    }.transition(.move(edge: .bottom))
                }
            }.padding()
        }
    }
    
    init() {
        let tracking = TrackingTargets.Instance()
        self.tracking = tracking
        print("Settings interval prompt \(tracking.intervalPrompt)");
        self.intervalPrompt = tracking.intervalPrompt;
        self.intervalSound = tracking.intervalSound;
        self.intervalVibrate = tracking.intervalVibrate;
        
        
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
