//
//  QLDevice.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

// MARK: - Structs for Behaviors and Services

struct GraphQLAppBehaviorItem: Codable {
    let id: String
    let abc: Bool?
    let order: Int
    let name: String
}

struct GraphQLAppBehaviorItemEx: Codable {
    let id: String
    let abc: Bool?
    let order: Int
    let name: String
    let isDuration: Bool
    let notStopped: Bool?
    let lastStart: Int?
}

struct GraphQLAppBehaviorItemInput: Codable {
    let id: String
    let abc: Bool?
    let order: Int
    let name: String
}

struct GraphQLAppServiceItem: Codable {
    let id: String
    let order: Int
    let name: String
    let trackedItems: [String]
    let percentage: Bool
    let modifications: [String]
}

struct GraphQLAppServiceItemInput: Codable {
    let id: String
    let order: Int
    let name: String
}

// MARK: - Structs for App and Student Summaries

struct QLAppSummary: Codable {
    let deviceId: String
    let name: String
    let tags: [String]
    let groups: [String]?
    let studentId: String?
    let studentName: String?
    let behaviors: [GraphQLAppBehaviorItem]?
    let responses: [GraphQLAppBehaviorItem]?
    let services: [GraphQLAppServiceItem]?
    let textAlerts: Bool?
}

struct GraphQLAppStudent: Codable {
    let studentId: String
    let studentName: String
    let license: String?
    let groups: [String]
    let behaviors: [GraphQLAppBehaviorItem]
    let responses: [GraphQLAppBehaviorItem]
    let services: [GraphQLAppServiceItem]
}

struct GraphQLAppStudentEx: Codable {
    let studentId: String
    let studentName: String
    let license: String?
    let groups: [String]
    let abc: QLAbcCollection
    let behaviors: [GraphQLAppBehaviorItemEx]
    let responses: [GraphQLAppBehaviorItemEx]
    let services: [GraphQLAppServiceItem]
}

struct GraphQLAppStudentInput: Codable {
    let studentId: String
    let studentName: String
    let groups: [String]
    let behaviors: [GraphQLAppBehaviorItemInput]
    let responses: [GraphQLAppBehaviorItemInput]
    let services: [GraphQLAppServiceItemInput]
    let delete: Bool?
}

struct QLAppStudentSummaryTrackable: Codable {
    let id: String
    let name: String
    let baseline: Bool?
    let isDuration: Bool?
    let trackAbc: Bool?
}

struct QLAppStudentSummary: Codable {
    let studentId: String
    let nickname: String
    let abcAvailable: Bool?
    let restrictions: UserSummaryRestrictions
    let behaviors: [QLAppStudentSummaryTrackable]
    let responses: [QLAppStudentSummaryTrackable]
    let services: [QLAppStudentSummaryTrackable]
}

struct QLApp: Codable {
    let deviceId: String?
    let license: String
    let name: String
    let textAlerts: Bool
    let timezone: String
    let studentConfigs: [GraphQLAppStudent]
    let qrExpiration: Int?
    let tags: [QLTag]?
    let students: [QLAppStudentSummary]
}

struct QLAppDeviceConfiguration: Codable {
    let deviceId: String
    let license: String
    let textAlerts: Bool?
    let name: String
    let identity: String?
    let timezone: String
    let studentConfigs: [GraphQLAppStudentEx]
}

struct GraphQLAppInput: Codable {
    let deviceId: String?
    let license: String
    let name: String
    let textAlerts: Bool
    let timezone: String
    let studentConfigs: [GraphQLAppStudentInput]
    let qrExpiration: Int?
    let tags: [QLTag]?
    let deleted: Bool?
    let reassign: Bool?
}

struct GraphQLAppOutput: Codable {
    let deviceId: String
}

struct GraphQLIoTClickerBehaviorItem: Codable {
    let behaviorId: String
    let presses: Int
}

struct GraphQLIoTClickerSwitchCommand: Codable {
    let term: String
    let studentId: String
}

struct GraphQLIoTClicker: Codable {
    let dsn: String
    let deviceName: String
    let validated: Bool
    let events: [GraphQLIoTClickerBehaviorItem];
    let termSetup: Bool?
    let commands: [GraphQLIoTClickerSwitchCommand];
    let timezone: [String]
}

struct GraphQLDeviceCollection: Codable {
    let apps: [QLApp];
    let clickers: [GraphQLIoTClicker];
}

