//
//  StudentService.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/3/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation
import Amplify
import Network

class QLClient: ObservableObject {
    static private var _instance = QLClient()
    static func getInstance(user: MttUser? = nil) -> QLClient {
        if(user != nil) {
            QLClient._instance._user = user!
        }
        return QLClient._instance
    }
    
    private var _license: QLLicenseDetails
    public var license: QLLicenseDetails {
        get { return self._license }
        set { }
    }
    
    private var _user: MttUser?
    private let _monitor = NWPathMonitor()
    private var _connected = false
    
    private init() {
        Amplify.Logging.logLevel = .verbose
        self._license = QLLicenseDetails.Empty()
        
        if _monitor.currentPath.status == .satisfied {
            _connected = true
        } else {
            _connected = false
        }
        
        _monitor.pathUpdateHandler = { path in
            if(path.status == .satisfied) {
                self._connected = true
            } else {
                self._connected = false
            }
        }
    }
    
    func trackEvent(_ message: QLMessageQueueItem) async -> Bool {
        return await handleMutate(QLQueries.trackEvent(studentId: message.studentId!, data: QLReportDataInput(dateEpoc: message.dateEpoc!, behavior: message.behaviorId!, service: message.serviceId ?? "", reported: true, score: 0, isManual: false, abc: QLReportDataAbcInput(a: message.antecedent ?? "", c: message.consequence ?? ""), intensity: message.intensity, duration: message.duration!, notStopped: message.notStopped!, redoDurations: false)), notifyError: false) != nil
    }
    
    func appendNote(_ message: QLMessageQueueItem) async -> Bool {
        return await handleMutate(QLQueries.updateNote(input: message.note!), notifyError: false) != nil
    }
    
    func displatchMessage(body: QLMessageQueueItem) async -> Bool {
        if(body.note != nil) {
            return await self.appendNote(body)
        } else {
            return await self.trackEvent(body)
        }
    }
    
    func getStudent(id: String) async throws -> QLStudent? {
        return try await handleQuery(QLQueries.getStudent(studentId: id))
    }
    
    func getStudents() async throws -> [QLStudentSummary] {
        
        let retval = try? await handleQuery(QLQueries.getStudents(true, false))
        
        if(retval == nil) {
            let userSettings = UserDefaults.standard
            let defaultRet = userSettings.string(forKey: "GraphQL.getDefinitionEnc")
            
            if(defaultRet == nil || defaultRet == "") {
                return []
            }
            
            let decryptedData = defaultRet!.decrypt()
            if(decryptedData == nil) {
                return []
            }
            
            return decryptedData?.decode() ?? []
        }
        
        UserDefaults.standard.setValue(String.encode(retval)?.encrypt(), forKey: "GraphQL.getDefinitionEnc")
        return retval!
    }
    
    func updateStudent(student: QLStudentInput) async throws -> QLStudent? {
        return try await handleQuery(QLQueries.updateStudent(student: student))
    }
    
    
    func getUser() async throws -> QLUser? {
        return try await handleQuery(QLQueries.getUser())
    }
    
    func getLicenses(licenses: [String]) async throws -> [QLLicenseDetails]? {
        return try await handleQuery(QLQueries.getLicenses(licenses: licenses))
    }
    
    private func handleQuery<T>(_ request: GraphQLRequest<T>, notifyError: Bool = true) async throws -> T? {
        do {
            if(await self._user!.getSession()) {
                let queryAction = try await Amplify.API.query(request: request)
                let result = try queryAction.get()
                return result
            }
        } catch let qlerror as GraphQLError {
            print("Pailed to make call", qlerror)
            if(notifyError) {
                throw qlerror
            }
        } catch let error as APIError {
            print("Failed to get user:", error)
            if(notifyError) {
                throw error
            }
        } catch {
            print("Unexpected error: \(error)")
            if(notifyError) {
                throw error
            }
        }
        return nil
    }
    
    private func handleMutate<T>(_ request: GraphQLRequest<T>, notifyError: Bool = true) async -> T? {
        do {
            if(await self._user!.getSession()) {
                let queryAction = try await Amplify.API.mutate(request: request)
                let result = try queryAction.get()
                return result
            }
        } catch let qlerror as GraphQLError {
            print("Pailed to make call", qlerror)
        } catch let error as APIError {
            print("Failed to get user:", error)
        } catch {
            if(error.localizedDescription == "Access Denied") {
                return nil
            }
            print("Unexpected error: \(error)")
        }
        return nil
    }
}
