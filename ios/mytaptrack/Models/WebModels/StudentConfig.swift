//
//  StudentConfig.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/3/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

class StudentConfigTrackable: ObservableObject, Identifiable {
    static func Empty(order: Int) -> StudentConfigTrackable {
        let retval = StudentConfigTrackable(QLTrackable(daytime: true, id: UUID().uuidString, name: "", desc: "", isArchived: false, isDuration: false, targets: [], trackAbc: false, baseline: false, managed: false, requireResponse: false, tags: []), order)
        return retval;
    }
    var qldata: QLTrackable
    var id: String?
    @Published
    var name: String
    @Published
    var desc: String
    @Published
    var isDuration: Bool
    var daytime: Bool
    var order: Int
    @Published
    var isArchived: Bool
    
    
    init(_ input: QLTrackable, _ order: Int) {
        qldata = input
        self.id = input.id
        self.name = input.name
        self.desc = input.desc ?? ""
        self.isDuration = input.isDuration ?? false
        self.daytime = input.daytime ?? true
        self.order = order
        self.isArchived = input.isArchived ?? false
    }
    
    func getQLBehavior() -> QLTrackable {
        return QLTrackable(daytime: daytime, id: id ?? "", name: name, desc: desc, isArchived: isArchived, isDuration: isDuration, targets: qldata.targets ?? [], trackAbc: qldata.trackAbc ?? false, baseline: qldata.baseline ?? false, managed: qldata.managed ?? false, requireResponse: qldata.requireResponse ?? false, tags: qldata.tags ?? [])
    }
}

class StudentConfig: ObservableObject, Identifiable {
    private var _input: QLStudent
    @Published var id: String?
    @Published var behaviors: [StudentConfigTrackable]
    
    @Published var firstName: String
    @Published var lastName: String
    @Published var nickname: String
    @Published var schoolId: String
    
    let allowEditInfo: Bool
    let allowEditBehaviors: Bool
    
    init(_ input: QLStudent) {
        _input = input
        self.id = input.studentId
        self.firstName = input.details.firstName
        self.lastName = input.details.lastName
        self.nickname = input.details.nickname ?? ""
        self.schoolId = input.details.schoolId ?? ""
        
        self.allowEditInfo = input.restrictions.info == .admin
        self.allowEditBehaviors = input.restrictions.behavior == .admin
        
        self.behaviors = []
        var counter = 0;
        input.behaviors.forEach { item in
            self.behaviors.append(StudentConfigTrackable(item, counter))
            counter += 1
        }
        
    }
    
    func save() async throws {
        _input.details.firstName = firstName
        _input.details.lastName = lastName
        _input.details.nickname = nickname
        _input.details.schoolId = schoolId
        _input.behaviors = self.behaviors.map({ trackable in
            return trackable.getQLBehavior()
        })
        
        let tracking = TrackingTargets.Instance()
        
        if(_input.license == nil) {
            let license = try await tracking.user.getLicense()
            if(license != nil) {
                _input.license = license!.license
                _input.licenseDetails = QLLicenseSummary(fullYear: license!.multiCount == 0, flexible: license!.multiCount > 0, services: false, transferable: false)
            }
        }
        
        let result = try await QLClient.getInstance().updateStudent(student: QLStudentInput(studentId: _input.studentId, license: _input.license!, licenseDetails: QLStudentLicenseSummaryInput(licenseSummary: _input.licenseDetails!), schoolStudentId: _input.schoolStudentId, details: _input.details, archived: _input.archived, milestones: _input.milestones, abc: _input.abc, absences: nil, behaviors: _input.behaviors, responses: _input.responses, services: _input.services, futureExclusions: _input.futureExclusions, dashboard: _input.dashboard, scheduleCategories: _input.scheduleCategories))
        
        
        if(result != nil) {
            _input.studentId = result!.studentId
            _input.behaviors = result!.behaviors
            _input.responses = result!.responses
            _input.services = result!.services
            
            var s = tracking.items.first { target in
                return target.token == _input.studentId
            }
            
            let ss = QLStudentSummary(studentId: _input.studentId, details: _input.details, tracking: QLStudentSummary.Tracking(service: false, behavior: true), awaitingResponse: false, alertCount: 0)
            
            let name = _input.details.nickname ?? "\(_input.details.firstName) \(_input.details.lastName)"
            
            if(s != nil) {
                var index = 0
                s!.name = name
                DispatchQueue.main.sync {
                    s?.behaviors = (result?.behaviors.filter({ b in
                        return b.isArchived != true
                    }).map({ b in
                        index += 1
                        return MttQLBehavior(behavior: b, student: ss, order: index)
                    }) ?? []) as [IMttBehavior]
                }
            } else {
                s = MttTarget(student: ss, service: QLClient.getInstance())
                
            }
            await tracking.appendTarget(r: s!)
        }
    }
}
