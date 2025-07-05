//
//  MttUser.swift
//  mytaptrack
//
//  Created by Nikody Keating on 4/22/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation
import Amplify
import AWSCognitoAuthPlugin
import Network

class MttUserInfo: ObservableObject {
    @Published private var _name: String
    @Published private var _firstName: String
    @Published private var _lastName: String
    @Published private var _email: String
    @Published private var _state: String
    @Published private var _zip: String
    @Published private var _license: String?
    
    var name: String {
        get { return self._name }
        set {
            self._name = newValue
        }
    }
    var firstName: String {
        get { return self._firstName }
        set {
            self._firstName = newValue
        }
    }
    var lastName: String {
        get { return self._lastName }
        set { self._lastName = newValue }
    }
    var email: String {
        get { return self._email }
        set { self._email = newValue }
    }
    var state: String {
        get { return self._state }
        set { self._state = newValue }
    }
    var zip: String {
        get { return self._zip }
        set { self._zip = newValue }
    }
    var license: String? {
        get { return self._license }
    }
    init(user: QLUser?) {
        self._name = user?.name ?? ""
        self._firstName = user?.firstName ?? ""
        self._lastName = user?.lastName ?? ""
        self._email = user?.email ?? ""
        self._state = user?.state ?? ""
        self._zip = user?.zip ?? ""
        self._license = user?.majorFeatures.license
    }
}

class MttUser: ObservableObject {
    let network = NWPathMonitor()
    
    @Published
    var loggingIn: Bool = false
    
    @Published
    var networkConnected: Bool = false
    
    @Published
    var error: String = ""
    
    @Published
    private var user: AuthUser? = nil
    private var _auth: AuthSession? = nil
    private var _authTask: Task<Any, Error>?
    private var _licenseDetails: QLLicenseDetails? = nil
    
    @Published
    var info: MttUserInfo = MttUserInfo(user: nil)
    
    var userId: String? {
        get { return user?.userId }
    }
    
    init() {
        self._authTask = Task {
            do {
                return await getSession(true)
            } catch {
                print("Error during auth session retrieval: \(error)")
            }
        }
        
        network.pathUpdateHandler = { path in
            if(path.status == .satisfied) {
                self.networkConnected = true
            } else {
                self.networkConnected = false
            }
        }
        
        _ = Amplify.Hub.listen(to: .auth, eventName: HubPayload.EventName.Auth.sessionExpired) { payload in
            self.user = nil
            self._auth = nil
            self._authTask = nil
            
            Task {
                _ = await Amplify.Auth.signOut()
            }
        }
        _ = Amplify.Hub.listen(to: .auth, eventName: HubPayload.EventName.Auth.signInAPI, listener: { payload in
//            let errObj = payload.data as! AuthError?
//            if(errObj..failure.notAuthorized != nil) {
//                self.error = payload.data!!.failure!!.notAuthorized!!.join("\n")
//            } else {
//                self.error = ""
//            }
            self.error = payload.eventName
        })
        _ = Amplify.Hub.listen(to: .auth, eventName: HubPayload.EventName.Auth.signedIn) { payload in
            Task {
                _ = await self.getSession(true)
                try? await TrackingTargets.Instance().load(true)
            }
        }
        _ = Amplify.Hub.listen(to: .auth, eventName: HubPayload.EventName.Auth.signedOut, listener: { payload in
            Task {
                try? await TrackingTargets.Instance().load(true)
            }
        })
    }
    
    func signIn() async {
        _ = try? await Amplify.Auth.signInWithWebUI()
        self._authTask = Task {
            await getSession(true)
        }
    }
    
    func logout() async {
        _ = await Amplify.Auth.signOut()
        self._auth = nil
        self.user = nil
        self.loggingIn = false
    }
    
    func getSession(_ refresh: Bool = false) async -> Bool {
        if(self._auth != nil) {
            return true
        }
        
        if(!refresh) {
            if(self._authTask == nil) {
                return false;
            }
            
            _ = await self._authTask!.result;
            if(self._auth != nil) {
                return true
            }
            return false
        } else {
            do {
                var user: AuthUser? = nil
                if(SystemConfig.Instance().amplifyConfigured) {
                    user = try? await Amplify.Auth.getCurrentUser()
                }
                DispatchQueue.main.async {
                    self.user = user
                }
                if(user != nil) {
                    let auth = try await Amplify.Auth.fetchAuthSession()
                    if(auth.isSignedIn != true) {
                        self.user = nil
                        self._auth = nil
                        self.loggingIn = false
                    } else {
                        self._auth = auth
                        self.loggingIn = true
                        Task {
                            try? await self.getUserDetails()
                        }
                    }
                    return true
                }
                return false
            } catch {
                print("Auth error occurred \(error)")
                return false
            }
        }
    }
    
    func getUserDetails() async throws {
        let result = try await QLClient.getInstance().getUser()
        
        DispatchQueue.main.sync {
            self.info = MttUserInfo(user: result)
        }
    }
    
    func getLicense() async throws -> QLLicenseDetails? {
        if(_licenseDetails == nil) {
            let result = try await QLClient.getInstance().getLicenses(licenses: [info.license!])
            if(result != nil) {
                _licenseDetails = result![0]
            }
        }
        return _licenseDetails
    }
}
