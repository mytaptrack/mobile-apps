package com.mytaptrack.models.graphql.student.dashboard

import kotlinx.serialization.Serializable

@Serializable
class QLStudentDashboardSettingsSummary {
    var after45: String? = null
    var after150: String? = null
    var calculationType: String? = null
    var showTargets: Boolean? = null
    var averageDays: Int? = null
}
