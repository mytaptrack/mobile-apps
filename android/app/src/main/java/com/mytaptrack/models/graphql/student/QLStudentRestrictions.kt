package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
enum class AccessLevel: Serializable {
    Admin,
    Read,
    None
}

@kotlinx.serialization.Serializable
class StudentRestrictions: Serializable {
    var info: AccessLevel = AccessLevel.None
    var data: AccessLevel = AccessLevel.None
    var schedules: AccessLevel = AccessLevel.None
    var devices: AccessLevel = AccessLevel.None
    var team: AccessLevel = AccessLevel.None
    var comments: AccessLevel = AccessLevel.None
    var behavior: AccessLevel = AccessLevel.None
    var behaviors: Array<String>? = null
    var abc: AccessLevel = AccessLevel.None
    var milestones: AccessLevel = AccessLevel.None
    var reports: AccessLevel = AccessLevel.None
    var notifications: AccessLevel = AccessLevel.None
    var reportsOverride: Boolean? = null
    var transferLicense: Boolean? = null
    var documents: AccessLevel = AccessLevel.None

    var service: AccessLevel = AccessLevel.None
    var services: Array<String>? = null
    var serviceData: AccessLevel = AccessLevel.None
    var serviceGoals: AccessLevel = AccessLevel.None
    var serviceSchedule: AccessLevel = AccessLevel.None
}
