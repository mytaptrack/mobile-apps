package com.mytaptrack.models.graphql.input

class StudentRestrictionsInput {
    var info: String = ""
    var data: String = ""
    var schedules: String = ""
    var devices: String = ""
    var team: String = ""
    var comments: String = ""
    var behavior: String = ""
    var behaviors: Array<String> = arrayOf()
    var abc: String = ""
    var milestones: String = ""
    var reports: String = ""
    var notifications: String = ""
    var reportsOverride: Boolean = false
    var transferLicense: Boolean = false
    var documents: String = ""

    var service: String = ""
    var services: Array<String> = arrayOf()
    var serviceData: String = ""
    var serviceGoals: String = ""
    var serviceSchedule: String = ""
}
