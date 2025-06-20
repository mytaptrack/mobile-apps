package com.mytaptrack.models.graphql.student

import com.mytaptrack.models.graphql.student.dashboard.QLStudentDashboardSettings
import kotlinx.serialization.Serializable

@Serializable
class QLStudentInput {
    var studentId: String? = null
    var license: String = ""
    var licenseDetails: QLStudentLicenseSummaryInput = QLStudentLicenseSummaryInput()
    var schoolStudentId: String? = null
    var details: QLStudentDetails? = null
    var archived: Boolean? = null

    var milestones: Array<QLMilestone>? = null
    var abc: QLAbcCollection? = null

    var absences: Array<QLStudentAbsence>? = null
    var behaviors: Array<QLTrackable>? = null
    var responses: Array<QLTrackable>? = null
    var services: Array<QLServiceInput>? = null
    var futureExclusions: Array<Int>? = null

    var dashboard: QLStudentDashboardSettings? = null

    var scheduleCategories: Array<QLScheduleCategory>? = null

    constructor(studentId: String?, license: String, licenseDetails: QLStudentLicenseSummaryInput, schoolStudentId: String?, details: QLStudentDetails?, archived: Boolean?, milestones: Array<QLMilestone>?, abc: QLAbcCollection?, absences: Array<QLStudentAbsence>?, behaviors: Array<QLTrackable>?, responses: Array<QLTrackable>?, services: Array<QLService>?, futureExclusions: Array<Int>?, dashboard: QLStudentDashboardSettings?, scheduleCategories: Array<QLScheduleCategory>?) {
        if(behaviors != null) {
            for (item in behaviors) {
                if (item.targets == null) {
                    item.targets = arrayOf()
                }
            }
        }
        this.studentId = studentId
        this.license = license
        this.licenseDetails = licenseDetails
        this.schoolStudentId = schoolStudentId
        this.details = details
        this.archived = archived
        this.milestones = milestones
        this.abc = abc
        this.absences = absences
        this.behaviors = behaviors
        this.responses = responses
        this.services = services?.map { service ->
            QLServiceInput(
                service.id,
                service.name,
                service.desc,
                service.durationRounding,
                service.target,
                service.detailedTargets.map({ dt -> QLServiceInputDetailedTarget(dt) }).toTypedArray(),
                service.modifications,
                service.goals ?: QLServiceGoal(),
                service.startDate,
                service.endDate,
                service.isArchived
            )
        }?.toTypedArray() ?: arrayOf()
        this.futureExclusions = futureExclusions
        // Removing Dashboard for default update
        // this.dashboard = dashboard
        this.scheduleCategories = scheduleCategories
    }
}
