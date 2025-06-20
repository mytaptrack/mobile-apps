//
//  QLStudent.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation
import Amplify

// Define all used types as Codable to enable easy serialization and deserialization.

class QLDeleteDetails: Codable {
    var date: String?
    var by: String?
}

class QLStudentDetails: Codable, ObservableObject {
    var firstName: String
    var lastName: String
    var nickname: String?
    var schoolId: String?
    var tags: [QLTag]?
    
    init(firstName: String, lastName: String, nickname: String?, schoolId: String?, tags: [QLTag]? = nil) {
        self.firstName = firstName
        self.lastName = lastName
        self.nickname = nickname
        self.schoolId = schoolId
        self.tags = tags
    }
}

class QLStudentSummary: Model, Codable, ObservableObject {
    var studentId: String?
    var details: QLStudentDetails?
    var tracking: Tracking
    var lastTracked: String?
//    var awaitingResponse: Bool
//    var alertCount: Int
    var behaviors: [QLTrackable]
    var abc: QLAbcCollection? = nil

    class Tracking: Codable {
        var service: Bool
        var behavior: Bool
        
        init(service: Bool, behavior: Bool) {
            self.service = service
            self.behavior = behavior
        }
    }
    
    init(studentId: String? = nil, details: QLStudentDetails? = nil, tracking: Tracking, lastTracked: String? = nil, awaitingResponse: Bool, alertCount: Int) {
        self.studentId = studentId
        self.details = details
        self.tracking = tracking
        self.lastTracked = lastTracked
        self.behaviors = []
//        self.awaitingResponse = awaitingResponse
//        self.alertCount = alertCount
    }
}

class QLMilestone: Codable {
    var date: String?
    var description: String?
    var title: String?
}

class QLTrackableTargetMeasurement: Codable {
    var name: String
    var value: Double
}

class QLTrackableTarget: Codable {
    var measurement: String?
    var measurements: [QLTrackableTargetMeasurement]?
    var progress: Double?
    var target: Double?
    var targetType: String?
}

class QLTrackable: Codable, ObservableObject {
    var id: String
    var name: String
    var desc: String?
    var isArchived: Bool?
    var isDuration: Bool?
    var daytime: Bool?
    var targets: [QLTrackableTarget]?
    var trackAbc: Bool?
    var intensity: Int?
    var baseline: Bool?
    var managed: Bool?
    var requireResponse: Bool?
    var tags: [QLTag]?
    var graphs: BehaviorSettings?
    
    init(daytime: Bool, id: String, name: String, desc: String, isArchived: Bool, isDuration: Bool, targets: [QLTrackableTarget], trackAbc: Bool, baseline: Bool, managed: Bool, requireResponse: Bool, tags: [QLTag], graphs: BehaviorSettings? = nil, intensity: Int? = nil) {
        self.daytime = daytime
        self.id = id
        self.name = name
        self.desc = desc
        self.isArchived = isArchived
        self.isDuration = isDuration
        self.intensity = intensity
        self.targets = targets
        self.trackAbc = trackAbc
        self.baseline = baseline
        self.managed = managed
        self.requireResponse = requireResponse
        self.tags = tags
        self.graphs = graphs
    }
}

class QLStudentDocument: Codable {
    var id: String
    var name: String
    var timerange: TimeRange
    var size: Int
    var uploadDate: Int
    var complete: Bool

    class TimeRange: Codable {
        var start: Int
    }
}

class QLStudentNotification: Codable {
    var epoch: Int
    var behaviorId: String
}

class QLStudent: Codable, ObservableObject {
    static func NewStudent(license: QLLicenseDetails) -> QLStudent {
        return QLStudent(studentId: nil, license: license.license, licenseDetails: QLLicenseSummary(license), schoolStudentId: "", details: QLStudentDetails(firstName: "", lastName: "", nickname: "", schoolId: "", tags: []), archived: false, milestones: [], behaviors: [], dashboard: StudentDashboardSettings(), restrictions: UserSummaryRestrictions.Admin(), features: license.features, notifications: [])
    }
    
    var studentId: String?
    var license: String?
    var licenseDetails: QLLicenseSummary?
    var schoolStudentId: String?
    var details: QLStudentDetails
    var lastTracked: String?
    var lastUpdateDate: String?
    var archived: Bool?
    var milestones: [QLMilestone]?
    var abc: QLAbcCollection?
    var behaviors: [QLTrackable]
    var responses: [QLTrackable]?
    var services: [QLService]?
    var documents: [QLStudentDocument]?
    var futureExclusions: [Int]?
    var dashboard: StudentDashboardSettings?
    var restrictions: UserSummaryRestrictions
    var features: QLLicenseFeatures?
    var scheduleCategories: [ScheduleCategory]?
    var notifications: [QLStudentNotification]?
    
    init(studentId: String? = nil, license: String? = nil, licenseDetails: QLLicenseSummary? = nil, schoolStudentId: String? = nil, details: QLStudentDetails, lastTracked: String? = nil, lastUpdateDate: String? = nil, archived: Bool? = nil, milestones: [QLMilestone]? = nil, abc: QLAbcCollection? = nil, behaviors: [QLTrackable], responses: [QLTrackable]? = nil, services: [QLService]? = nil, documents: [QLStudentDocument]? = nil, futureExclusions: [Int]? = nil, dashboard: StudentDashboardSettings, restrictions: UserSummaryRestrictions, features: QLLicenseFeatures, scheduleCategories: [ScheduleCategory]? = nil, notifications: [QLStudentNotification]) {
        self.studentId = studentId
        self.license = license
        self.licenseDetails = licenseDetails
        self.schoolStudentId = schoolStudentId
        self.details = details
        self.lastTracked = lastTracked
        self.lastUpdateDate = lastUpdateDate
        self.archived = archived
        self.milestones = milestones
        self.abc = abc
        self.behaviors = behaviors
        self.responses = responses
        self.services = services
        self.documents = documents
        self.futureExclusions = futureExclusions
        self.dashboard = dashboard
        self.restrictions = restrictions
        self.features = features
        self.scheduleCategories = scheduleCategories
        self.notifications = notifications
    }
}

struct QLStudentAbsence: Codable {
    var start: Int64
    var end: Int64
    var note: String
}

struct QLStudentLicenseSummaryInput: Codable {
    var fullYear: Bool?
    var flexible: Bool?
    var services: Bool?
    var transferable: Bool?
    
    init(licenseSummary: QLLicenseSummary) {
        fullYear = licenseSummary.fullYear
        flexible = licenseSummary.flexible
        services = licenseSummary.services
        transferable = licenseSummary.transferable
    }
}

class QLStudentInput: Codable {
    var studentId: String?
    var license: String
    var licenseDetails: QLStudentLicenseSummaryInput
    var schoolStudentId: String?
    var details: QLStudentDetails?
    var archived: Bool?

    var milestones: [QLMilestone]?
    var abc: QLAbcCollection?

    var absences: [QLStudentAbsence]?
    var behaviors: [QLTrackable]?
    var responses: [QLTrackable]?
    var services: [QLServiceInput]?
    var futureExclusions: [Int]?

    var dashboard: StudentDashboardSettings?

    var scheduleCategories: [ScheduleCategory]?
    
    init(studentId: String?, license: String, licenseDetails: QLStudentLicenseSummaryInput, schoolStudentId: String?, details: QLStudentDetails?, archived: Bool?, milestones: [QLMilestone]?, abc: QLAbcCollection?, absences: [QLStudentAbsence]?, behaviors: [QLTrackable]?, responses: [QLTrackable]?, services: [QLService]?, futureExclusions: [Int]?, dashboard: StudentDashboardSettings?, scheduleCategories: [ScheduleCategory]?) {
        self.studentId = studentId
        self.license = license
        self.licenseDetails = licenseDetails
        self.schoolStudentId = schoolStudentId
        self.details = details
        self.archived = archived
        self.milestones = milestones
        self.abc = abc
        self.absences = absences
        self.behaviors = behaviors
        self.responses = responses
        self.services = services.map({ serviceArray in
            return serviceArray.map { service in
                return QLServiceInput(name: service.name, target: service.target, detailedTargets: service.detailedTargets.map({ dt in return QLServiceInputDetailedTarget(input: dt) }), modifications: service.modifications, goals: service.goals, startDate: service.startDate, endDate: service.endDate, isArchived: service.isArchived)
            }
            
        })
        self.futureExclusions = futureExclusions
        self.dashboard = dashboard
        self.scheduleCategories = scheduleCategories
    }
}

// Enumerations need to be defined outside any struct
enum QLMeasurementType: String, Codable {
    case event = "Event"
    case avg = "Avg"
    case sum = "Sum"
    case max = "Max"
    case min = "Min"
}

class Activity: Codable, Hashable {
    static func == (lhs: Activity, rhs: Activity) -> Bool {
        return lhs.id == rhs.id
    }
    
    var startTime: String
    var endTime: String
    var title: String
    var comments: String?
    var id: String?
    var timezone: String?
    
    init(startTime: String, endTime: String, title: String, comments: String? = nil, id: String? = nil, timezone: String? = nil) {
        self.startTime = startTime
        self.endTime = endTime
        self.title = title
        self.comments = comments
        self.id = id
        self.timezone = timezone
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.startTime = try container.decode(String.self, forKey: .startTime)
        self.endTime = try container.decode(String.self, forKey: .endTime)
        self.title = try container.decode(String.self, forKey: .title)
        self.comments = try container.decodeIfPresent(String.self, forKey: .comments)
        self.id = try container.decodeIfPresent(String.self, forKey: .id)
        self.timezone = try container.decodeIfPresent(String.self, forKey: .timezone)
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

class ActivityGroup: Codable, Hashable, Identifiable {
    static func == (lhs: ActivityGroup, rhs: ActivityGroup) -> Bool {
        return lhs.id == rhs.id
    }
    
    var userId: String
    var id: String
    var details: ActivityGroupDetails
    var version: Int
    
    init(userId: String, id: String, details: ActivityGroupDetails, version: Int) {
        self.userId = userId
        self.id = id
        self.details = details
        self.version = version
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.userId = try container.decode(String.self, forKey: .userId)
        self.id = try container.decode(String.self, forKey: .id)
        self.details = try container.decode(ActivityGroupDetails.self, forKey: .details)
        self.version = try container.decode(Int.self, forKey: .version)
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

class ActivityGroupDetails: Codable {
    var activities: [Activity]
    var name: String
    var applyDays: [Int];
    var startDate: String?
    var deleted: Bool?
    
    init(activities: [Activity], name: String, applyDays: [Int], startDate: String? = nil, deleted: Bool? = nil) {
        self.activities = activities
        self.name = name
        self.applyDays = applyDays
        self.startDate = startDate
        self.deleted = deleted
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.activities = try container.decode([Activity].self, forKey: .activities)
        self.name = try container.decode(String.self, forKey: .name)
        self.applyDays = try container.decode([Int].self, forKey: .applyDays)
        self.startDate = try container.decodeIfPresent(String.self, forKey: .startDate)
        self.deleted = try container.decodeIfPresent(Bool.self, forKey: .deleted)
    }
}

class ActivityGroupSummary: Codable {
    var id: String
    var name: String
}

class ScheduleCategory: Codable {
    var name: String
    var schedules: [ActivityGroupDetails]
}

// MARK: - ABC Collections

class QLAbcCollection: Codable {
    var name: String?
    var tags: [String]?
    var antecedents: [String]
    var consequences: [String]
    var overwrite: Bool?
}

class QLAbcCollectionInput: Codable {
    var name: String?
    var tags: [String]
    var antecedents: [String]
    var consequences: [String]
    var overwrite: Bool?
}

enum QLScheduleItemType: String, Codable {
    case Scheduled = "Scheduled"
    case Makeup = "Makeup"
}

class QLServiceInputDetailedTarget: Codable {
    var date: Int64
    var target: Int
    var groupId: Int
    var type: QLScheduleItemType
    
    init(input: QLServiceDetailedTarget) {
        date = input.date
        target = input.target
        groupId = input.groupId
        type = input.type
    }
}

// MARK: - Service and Report Definitions

class QLServiceInput: Codable {
    var id: String?
    var name: String
    var desc: String?
    var durationRounding: Int?
    var target: Int?
    var detailedTargets: [QLServiceInputDetailedTarget]
    var modifications: [String]
    var goals: QLServiceGoal
    var startDate: Int
    var endDate: Int
    var isArchived: Bool?
    
    init(id: String? = nil, name: String, desc: String? = nil, durationRounding: Int? = nil, target: Int?, detailedTargets: [QLServiceInputDetailedTarget], modifications: [String], goals: QLServiceGoal, startDate: Int, endDate: Int, isArchived: Bool?) {
        self.id = id
        self.name = name
        self.desc = desc
        self.durationRounding = durationRounding
        self.target = target
        self.detailedTargets = detailedTargets
        self.modifications = modifications
        self.goals = goals
        self.startDate = startDate
        self.endDate = endDate
        self.isArchived = isArchived
    }
}

class QLStudentServiceGoalTarget: Codable {
    var name: String
    var startAt: Int
    var goal: Int
}

class QLServiceGoal: Codable {
    var trackGoalPercent: Bool
    var goalTargets: [QLStudentServiceGoalTarget]
}

enum Measurement: String, Codable {
    case min = "min"
    case hr = "hr"
}

class QLService: Codable {
    var id: String
    var name: String
    var startDate: Int
    var endDate: Int
    var desc: String?
    var measurementUnit: Measurement?
    var durationRounding: Int?
    var isDuration: Bool?
    var isArchived: Bool?
    var goals: QLServiceGoal
    var modifications: [String]
    var target: Int?
    var detailedTargets: [QLServiceDetailedTarget]
    var currentBalance: Int?
    var lastUpdateDate: Int?
}

// MARK: - License App Template Structures

class QLLicenseAppTemplate: Codable {
    var name: String
    var desc: String?
    var events: [QLTrackTemplateBehavior]
    var tags: [String]
    var parentTemplate: String?
}

class QLLicenseAppTemplateInput: Codable {
    var name: String
    var desc: String?
    var events: [QLTrackTemplateBehaviorInput]
    var tags: [String]
    var parentTemplate: String?
}

// MARK: - Track Template Behavior Structures

class QLTrackTemplateBehavior: Codable {
    var name: String
    var desc: String?
    var track: Bool?
    var abc: Bool?
    var order: Int
}

class QLTrackTemplateBehaviorInput: Codable {
    var name: String
    var desc: String?
    var track: Bool?
    var abc: Bool?
    var order: Int
}

enum ScheduleItemType: String, Codable {
    case Scheduled = "Scheduled"
    case Makeup = "Makeup"
}

class QLServiceDetailedTarget: Codable {
    var date: Int64
    var target: Int
    var groupId: Int
    var type: QLScheduleItemType
}
