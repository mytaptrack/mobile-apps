package com.mytaptrack.models.graphql.student.dashboard

import kotlinx.serialization.Serializable

@Serializable
class QLStudentDashboardSettingsVelocity {
    var enabled: Boolean = true
    var trackedEvent: String = ""
}
