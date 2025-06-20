package com.mytaptrack.models.graphql.student.dashboard

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLStudentDashboardSettings: Serializable {
    var behaviors: Array<QLDashboardBehaviorSettings>? = null
    var responses: Array<QLDashboardBehaviorSettings>? = null
    var antecedents: Array<QLAntecedentSettings>? = null
    var devices: Array<QLDashboardDeviceSettings>? = null
    var velocity: QLStudentDashboardSettingsVelocity = QLStudentDashboardSettingsVelocity()
    var summary: QLStudentDashboardSettingsSummary = QLStudentDashboardSettingsSummary()
    var autoExcludeDays: Array<Int>? = null
    var measurementUnit: String? = null
    var chartType: String? = null
    var showExcludedChartGaps: Boolean? = null
}