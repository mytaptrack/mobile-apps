//
//  QLLicense.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

// MARK: - License Features Input Structure

class QLLicenseFeaturesInput: Codable {
    var snapshot: Bool
    var snapshotConfig: QLSnapshotConfigInput?
    var dashboard: Bool
    var browserTracking: Bool
    var download: Bool
    var manage: Bool
    var supportChanges: Bool
    var schedule: Bool
    var devices: Bool
    var behaviorTargets: Bool
    var response: Bool
    var emailTextNotifications: Bool
    var manageStudentTemplates: Bool?
    var manageResponses: Bool?
    var abc: Bool
    var notifications: Bool
    var appGroups: Bool
    var documents: Bool
    var intervalWBaseline: Bool
    var personal: PersonalSubscriptionType?
    var displayTags: [QLLicenseDisplayTagsInput]?
}

// MARK: - Snapshot Config Input Structure

class QLSnapshotConfigInput: Codable {
    var low: String
    var medium: String
    var high: String
    var measurements: [QLSnapshotConfigMeasurementInput]
}

class QLSnapshotConfigMeasurementInput: Codable {
    var name: String
    var order: Int
}

// MARK: - Personal Subscription Type Enum

enum PersonalSubscriptionType: String, Codable {
    case individual = "Individual"
    case group = "Group"
    case none = "None"
}

class QLLicenseDisplayTagsInput: Codable {
    var order: Int
    var tagName: String
}

// MARK: - License Details

class QLLicenseDetails: Codable {
    static func Empty() -> QLLicenseDetails {
        return QLLicenseDetails(features: QLLicenseFeatures.Empty(), tags: QLLicenseTags.Empty())
    }
    
    var license: String?
    var customer: String
    var singleCount: Int
    var singleUsed: Int
    var multiCount: Int
    var appLimit: Int?
    var serviceCount: Int?
    var serviceUsed: Int? = 0
    var admins: [String]? = []
    var emailDomain: String? = nil
    var expiration: String = ""
    var mobileTemplates: [QLLicenseAppTemplate]? = []
    var studentTemplates: [QLLicenseStudentTemplate]? = []
    var features: QLLicenseFeatures
    var abcCollections: [QLAbcCollection]?
    var serviceSampleStudents: Bool?
    var tags: QLLicenseTags?
    
    init(license: String? = nil, customer: String = "", singleCount: Int = 0, singleUsed: Int = 0, multiCount: Int = 0, appLimit: Int? = nil, serviceCount: Int = 0, serviceUsed: Int = 0, admins: [String] = [], emailDomain: String? = nil, expiration: String = "", mobileTemplates: [QLLicenseAppTemplate] = [], features: QLLicenseFeatures, abcCollections: [QLAbcCollection] = [], serviceSampleStudents: Bool = false, tags: QLLicenseTags) {
        self.license = license
        self.customer = customer
        self.singleCount = singleCount
        self.singleUsed = singleUsed
        self.multiCount = multiCount
        self.appLimit = appLimit
        self.serviceCount = serviceCount
        self.serviceUsed = serviceUsed
        self.admins = admins
        self.emailDomain = emailDomain
        self.expiration = expiration
        self.mobileTemplates = mobileTemplates
        self.features = features
        self.abcCollections = abcCollections
        self.serviceSampleStudents = serviceSampleStudents
        self.tags = tags
    }
}

class QLLicenseDetailsInput: Codable {
    var license: String?
    var customer: String
    var singleCount: Int
    var multiCount: Int
    var appLimit: Int?
    var admins: [String]
    var emailDomain: String?
    var expiration: String
    var mobileTemplates: [QLLicenseAppTemplateInput]
    var studentTemplates: [QLLicenseStudentTemplateInput]
    var features: QLLicenseFeaturesInput?
    var abcCollections: [QLAbcCollectionInput]
    var tags: QLLicenseTagsInput
}

class QLLicenseTagSet: Codable {
    var name: String
    var tags: [String]
}

class QLLicenseTagSetInput: Codable {
    var name: String
    var tags: [String]
}

// MARK: - Tags

class QLLicenseTags: Codable {
    static func Empty() -> QLLicenseTags {
        return QLLicenseTags(devices: [])
    }
    
    var devices: [QLLicenseTagSet]
    
    init(devices: [QLLicenseTagSet]) {
        self.devices = devices
    }
}

class QLLicenseTagsInput: Codable {
    var devices: [QLLicenseTagSetInput]
}

class QLLicenseStudentTemplate: Codable {
    var name: String
    var desc: String?
    var behaviors: [QLStudentTemplateBehavior]
    var responses: [QLStudentTemplateBehavior]
    var appTemplates: [QLLicenseAppTemplate]
    var tags: [String]
}

class QLStudentTemplateBehavior: Codable {
    var name: String
    var desc: String?
    var isDuration: Bool
    var daytime: Bool?
    var baseline: Bool?
    var targets: [QLStudentTemplateBehaviorTarget]
}

class QLStudentTemplateBehaviorInput: Codable {
    var name: String
    var desc: String?
    var isDuration: Bool?
    var daytime: Bool?
    var baseline: Bool?
    var targets: [QLStudentTemplateBehaviorTargetInput]
}

class QLStudentTemplateBehaviorTargetInput: Codable {
    var targetType: String
    var target: Int
    var progress: Int?
    var measurements: [QLStudentTemplateBehaviorMeasurementInput]
    var measurement: QLMeasurementType?
}

// MARK: - Student Template Behavior Measurement

class QLStudentTemplateBehaviorMeasurement: Codable {
    var name: String
    var value: Int
}

// MARK: - Student Template Behavior Measurement Input

class QLStudentTemplateBehaviorMeasurementInput: Codable {
    var name: String
    var value: Int
}

// MARK: - Student Template Behavior Target

class QLStudentTemplateBehaviorTarget: Codable {
    var targetType: String
    var target: Int
    var progress: Int?
    var measurements: [QLStudentTemplateBehaviorMeasurement]
    var measurement: QLMeasurementType?
}

// MARK: - License Features

class QLLicenseFeatures: Codable {
    static func Empty() -> QLLicenseFeatures {
        return QLLicenseFeatures(snapshot: false, dashboard: false, browserTracking: false, download: false, duration: false, manage: false, supportChanges: false, schedule: false, devices: false, behaviorTargets: false, response: false, emailTextNotifications: false, abc: false, notifications: false, appGroups: false, documents: false, intervalWBaseline: false)
    }
    var snapshot: Bool
    var snapshotConfig: QLSnapshotConfig?
    var dashboard: Bool
    var browserTracking: Bool
    var download: Bool
    var duration: Bool
    var manage: Bool
    var supportChanges: Bool
    var schedule: Bool
    var devices: Bool
    var behaviorTargets: Bool
    var response: Bool
    var emailTextNotifications: Bool
    var manageStudentTemplates: Bool?
    var manageResponses: Bool?
    var abc: Bool
    var notifications: Bool
    var appGroups: Bool
    var documents: Bool
    var intervalWBaseline: Bool
    var personal: PersonalSubscriptionType?
    var displayTags: [QLLicenseDisplayTags]?
    
    init(snapshot: Bool, snapshotConfig: QLSnapshotConfig? = nil, dashboard: Bool, browserTracking: Bool, download: Bool, duration: Bool, manage: Bool, supportChanges: Bool, schedule: Bool, devices: Bool, behaviorTargets: Bool, response: Bool, emailTextNotifications: Bool, manageStudentTemplates: Bool? = nil, manageResponses: Bool? = nil, abc: Bool, notifications: Bool, appGroups: Bool, documents: Bool, intervalWBaseline: Bool, personal: PersonalSubscriptionType? = nil, displayTags: [QLLicenseDisplayTags]? = nil) {
        self.snapshot = snapshot
        self.snapshotConfig = snapshotConfig
        self.dashboard = dashboard
        self.browserTracking = browserTracking
        self.download = download
        self.duration = duration
        self.manage = manage
        self.supportChanges = supportChanges
        self.schedule = schedule
        self.devices = devices
        self.behaviorTargets = behaviorTargets
        self.response = response
        self.emailTextNotifications = emailTextNotifications
        self.manageStudentTemplates = manageStudentTemplates
        self.manageResponses = manageResponses
        self.abc = abc
        self.notifications = notifications
        self.appGroups = appGroups
        self.documents = documents
        self.intervalWBaseline = intervalWBaseline
        self.personal = personal
        self.displayTags = displayTags
    }
}

// MARK: - Snapshot Config Measurement

class QLSnapshotConfigMeasurement: Codable {
    var name: String
    var order: Int
}

// MARK: - Snapshot Config

class QLSnapshotConfig: Codable {
    var low: String
    var medium: String
    var high: String
    var measurements: [QLSnapshotConfigMeasurement]
}

class QLLicenseDisplayTags: Codable {
    var order: Int
    var tagName: String
}

class QLLicenseStudentTemplateInput: Codable {
    var name: String
    var desc: String?
    var behaviors: [QLStudentTemplateBehaviorInput]
    var responses: [QLStudentTemplateBehaviorInput]?
    var appTemplates: [QLLicenseAppTemplateInput]?
    var tags: [String]
}

class QLSchoolYear: Codable {
    var start: String
    var end: String
}

class QLLicenseSummary: Codable {
    var fullYear: Bool?
    var flexible: Bool?
    var services: Bool?
    var transferable: Bool?
    var expiration: String?
    var schoolYear: QLSchoolYear?
    
    init(fullYear: Bool? = nil, flexible: Bool? = nil, services: Bool, transferable: Bool, expiration: String? = nil, schoolYear: QLSchoolYear? = nil) {
        self.fullYear = fullYear
        self.flexible = flexible
        self.services = services
        self.transferable = transferable
        self.expiration = expiration
        self.schoolYear = schoolYear
    }
    init(_ from: QLLicenseDetails) {
        self.expiration = from.expiration
        self.flexible = false
        self.fullYear = false
        self.services = false
        self.transferable = false
        self.schoolYear = nil
    }
}
