//
//  QLUser.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

// Assuming QLLicenseSummary, UserSummaryRestrictions, and UserSummaryStatus are already defined in Swift and conform to Codable


enum UserSummaryStatus: String, Codable {
    case Verified = "Verified"
    case RemovalPending = "Removal Pending"
    case PendingVerification = "pending verification"
    case PendingApproval = "pending approval"
}

struct QLUserUpdate: Codable {
    var students: [QLUserUpdateStudent]
    // Add other properties from QLUserSummary if needed, like id, firstName, lastName, etc.
    var id: String?
    var firstName: String
    var lastName: String
    var name: String
    var email: String
    var state: String?
    var zip: String?
    var terms: String?
}

struct QLUserMajorFeatures: Codable {
    var license: String
    var behaviorTracking: Bool
    var serviceTracking: Bool
    var tracking: Bool
    var manage: Bool
}

class QLUser: Codable {
    var id: String?
    var firstName: String?
    var lastName: String?
    var name: String?
    var terms: String?
    var email: String?
    var state: String?
    var zip: String?
    var majorFeatures: QLUserMajorFeatures
}

struct QLUserSummaryStudent: Codable {
    var studentId: String
    var restrictions: UserSummaryRestrictions
    var services: Bool
    var behaviors: Bool
    var teamStatus: UserSummaryStatus
}

struct QLUserUpdateStudent: Codable {
    var studentId: String
    var restrictions: UserSummaryRestrictions
    var services: Bool
    var behaviors: Bool
    var teamStatus: UserSummaryStatus
    var deleted: Bool?
}

struct QLUserSummary: Codable {
    var id: String?
    var firstName: String
    var lastName: String
    var name: String
    var email: String
    var state: String?
    var zip: String?
    var terms: String?
    var students: [QLUserSummaryStudent]
}

struct LicenseStudentSummary: Codable {
    var id: String
    var name: String
    var firstName: String
    var lastName: String
    var schoolId: String
    var licenseDetails: QLLicenseSummary
    var behaviors: [Behavior]
    var services: [Service]

    struct Behavior: Codable {
        var id: String
        var name: String
    }

    struct Service: Codable {
        var id: String
        var name: String
    }
}

struct QLLicenseUsersResult: Codable {
    var users: [QLUserSummary]
    var students: [LicenseStudentSummary]
}
