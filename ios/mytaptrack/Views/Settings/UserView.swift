//
//  UserView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/22/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct UserView: View {
    var tracking: TrackingTargets
    @ObservedObject var user: MttUser
    
    var body: some View {
        NavigationStack {
            List {
                if(tracking.name != "") {
                    Text("Device: \(tracking.name)")
                }
                if(user.loggingIn) {
                    Section {
                        HStack {
                            Text("Email").foregroundColor(.gray)
                            TextField("Email", text: $user.info.email
                            ).disableAutocorrection(true).disabled(true)
                        }
                        HStack {
                            Text("Display Name").foregroundColor(.gray)
                            TextField("Display Name", text: $user.info.name).disableAutocorrection(true)
                        }
                        HStack {
                            Text("First Name").foregroundColor(.gray)
                            TextField("First Name", text: $user.info.firstName
                            ).disableAutocorrection(true)
                        }
                        HStack {
                            Text("Last Name").foregroundColor(.gray)
                            TextField("Last Name", text: $user.info.lastName
                            ).disableAutocorrection(true)
                        }
                        HStack {
                            Text("State Code").foregroundColor(.gray)
                            TextField("State", text: $user.info.state
                            ).disableAutocorrection(true)
                        }
                        HStack {
                            Text("Zip").foregroundColor(.gray)
                            TextField("Zip", text: $user.info.zip
                            ).disableAutocorrection(true).keyboardType(.numberPad)
                        }
                        
                        Button {
                            Task {
                                await user.logout()
                            }
                        } label: {
                            Text("Log Out")
                        }
                    }
                } else {
                    NavigationLink {
                        SignIn()
                    } label: {
                        Text("Sign In")
                    }

                }
            }
        }
    }
    
    init() {
        self.tracking = TrackingTargets.Instance()
        self.user = TrackingTargets.Instance().user
    }
}

struct UserView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        UserView()
    }
}
