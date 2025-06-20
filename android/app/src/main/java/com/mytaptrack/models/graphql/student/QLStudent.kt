package com.mytaptrack.models.graphql.student

import com.mytaptrack.models.graphql.license.QLLicenseFeatures
import com.mytaptrack.models.graphql.license.QLLicenseSummary
import com.mytaptrack.models.graphql.student.dashboard.QLStudentDashboardSettings
import java.io.Serializable

@kotlinx.serialization.Serializable
class QLStudent: Serializable {
    var studentId: String = ""
    var license: String = ""
    var licenseDetails: QLLicenseSummary = QLLicenseSummary()
    var schoolStudentId: String? = null
    var details: QLStudentDetails = QLStudentDetails()
    var lastTracked: String? = null
    var lastUpdateDate: String? = null
    var archived: Boolean? = null

    var milestones: Array<QLMilestone> = arrayOf()
    var abc: QLAbcCollection = QLAbcCollection()

    var absences: Array<QLStudentAbsence> = arrayOf()
    var behaviors: Array<QLTrackable> = arrayOf()
    var responses: Array<QLTrackable> = arrayOf()
    var services: Array<QLService> = arrayOf()
    var futureExclusions: Array<Int>? = arrayOf()
    var restrictions: StudentRestrictions = StudentRestrictions()
    var dashboard: QLStudentDashboardSettings = QLStudentDashboardSettings()
    var studentDashboard: QLStudentDashboardSettings = QLStudentDashboardSettings()
    var scheduleCategories: Array<QLScheduleCategory> = arrayOf()
    var features: QLLicenseFeatures = QLLicenseFeatures()

    var notifications: Array<QLStudentNotification> = arrayOf()

    fun getStudentInput(): QLStudentInput {
        return QLStudentInput(studentId, license, QLStudentLicenseSummaryInput(licenseDetails), schoolStudentId, details, archived, milestones, abc, absences, behaviors, responses, services, futureExclusions ?: arrayOf(), dashboard, scheduleCategories)
    }
}
