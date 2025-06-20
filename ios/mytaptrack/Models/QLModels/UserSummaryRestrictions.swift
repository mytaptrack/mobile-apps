//
//  UserSummaryRestrictions.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

// Define the enum with String and Codable conformance for serialization and deserialization
enum AccessLevel: String, Codable {
    case read = "Read"
    case admin = "Admin"
    case none = "No Access"
}

// Define the struct corresponding to the UserSummaryRestrictions interface
struct UserSummaryRestrictions: Codable {
    static func Admin() -> UserSummaryRestrictions {
        return UserSummaryRestrictions(info: .admin, data: .admin, schedules: .admin, devices: .admin, team: .admin, comments: .admin, behavior: .admin, abc: .admin, milestones: .admin, reports: .admin, notifications: .admin, documents: .admin, service: .admin, serviceData: .admin, serviceGoals: .admin, serviceSchedule: .admin)
    }
    
    static func ReadOnly() -> UserSummaryRestrictions {
        return UserSummaryRestrictions(info: .read, data: .read, schedules: .read, devices: .read, team: .read, comments: .read, behavior: .read, abc: .read, milestones: .read, reports: .read, notifications: .read, documents: .read, service: .read, serviceData: .read, serviceGoals: .read, serviceSchedule: .read)
    }
    
    var info: AccessLevel
    var data: AccessLevel
    var schedules: AccessLevel
    var devices: AccessLevel
    var team: AccessLevel
    var comments: AccessLevel
    var behavior: AccessLevel
    var behaviors: [String]?
    var abc: AccessLevel
    var milestones: AccessLevel
    var reports: AccessLevel
    var notifications: AccessLevel
    var reportsOverride: Bool?
    var transferLicense: Bool?
    var documents: AccessLevel

    var service: AccessLevel
    var services: [String]?
    var serviceData: AccessLevel?
    var serviceGoals: AccessLevel?
    var serviceSchedule: AccessLevel?
//    
//    init(info: AccessLevel, data: AccessLevel, schedules: AccessLevel, devices: AccessLevel, team: AccessLevel, comments: AccessLevel, behavior: AccessLevel, behaviors: [String]? = nil, abc: AccessLevel, milestones: AccessLevel, reports: AccessLevel, notifications: AccessLevel, reportsOverride: Bool? = nil, transferLicense: Bool? = nil, documents: AccessLevel, service: AccessLevel, services: [String]? = nil, serviceData: AccessLevel, serviceGoals: AccessLevel, serviceSchedule: AccessLevel) {
//        self.info = info
//        self.data = data
//        self.schedules = schedules
//        self.devices = devices
//        self.team = team
//        self.comments = comments
//        self.behavior = behavior
//        self.behaviors = behaviors
//        self.abc = abc
//        self.milestones = milestones
//        self.reports = reports
//        self.notifications = notifications
//        self.reportsOverride = reportsOverride
//        self.transferLicense = transferLicense
//        self.documents = documents
//        self.service = service
//        self.services = services
//        self.serviceData = serviceData
//        self.serviceGoals = serviceGoals
//        self.serviceSchedule = serviceSchedule
//    }
}
