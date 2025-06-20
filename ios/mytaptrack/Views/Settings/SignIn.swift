//
//  SignIn.swift
//  mytaptrack
//
//  Created by Nikody Keating on 4/21/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI
import Amplify

struct SignIn: View {
    @ObservedObject var _tracking: TrackingTargets
    private var window: UIWindow {
        guard
          let scene = UIApplication.shared.connectedScenes.first,
          let windowSceneDelegate = scene.delegate as? UIWindowSceneDelegate,
          let window = windowSceneDelegate.window as? UIWindow
        else {
          print("### BRUHH window didnt work")
          return UIWindow()
        }

        return window
      }
    
    @State
    var signingIn = false
    @State
    var email: String = ""
    @State
    var password: String = ""
    @State
    var error: String = ""
    @State
    var googleError: String = ""
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            Section {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 200)
                Spacer()
                
                if(_tracking.user.loggingIn) {
                    Image(systemName: "globe")
                        .imageScale(.large)
                        .foregroundColor(.accentColor)
                    Text("Hello, \(_tracking.user.info.name)!")
                    
                    Spacer()
                    Button("Logout") {
                        Task {
                            await Amplify.Auth.signOut()
                        }
                    }
                } else {
                    if(signingIn == false) {
                        TextInput("Email", text: $email, capitalizeFirst: false)
                        TextInput("Password", text: $password, isPassword: true)
                            .onSubmit() {
                                signIn()
                            }
                        
                        HStack {
                            Spacer()
                            Button("Sign in", systemImage: "lock") {
                                signIn()
                            }.font(.system(size: 20))
                            Spacer()
                        }
                        if(error != "") {
                            Text(error)
                        }
                    } else {
                        ProgressView()
                    }
                }
            }
            
            Section {
                HStack {
                    Spacer()
                    Button("Sign in with Google") {
                        signInWithGoogle()
                    }
                    Spacer()
                }
            }
        }
    }
    
    init() {
        self._tracking = TrackingTargets.Instance()
    }
    
    func signInWithGoogle() {
        googleError = ""
        signingIn = true
        Task {
            do {
                _ = try await Amplify.Auth.signInWithWebUI(for: .google, presentationAnchor: window)
            } catch let error as AuthError {
                self.googleError = error.errorDescription.description
            } catch {
                self.googleError = error.localizedDescription
            }
            
            DispatchQueue.main.async {
                signingIn = false
                if(self.googleError == "") {
                    dismiss()
                }
            }
        }
    }
    func signIn() {
        signingIn = true
        let username: String = self.email
        let password: String = String(self.password)
        Task {
            self.error = ""
            do {
                _ = try await Amplify.Auth.signIn(username: username, password: password)
            } catch let error as AuthError {
                self.error = error.errorDescription.description
            } catch {
            }
            
            DispatchQueue.main.async {
                signingIn = false
                if(self.error == "") {
                    dismiss()
                }
            }
        }
    }
    
}

struct SignInView_Previews: PreviewProvider {
    static var b = TrackingTargets.Instance().loadDemo()
    static var previews: some View {
        SignIn()
    }
}
