package com.mytaptrack.models.graphql.student.dashboard

import com.mytaptrack.models.graphql.student.QLBehaviorSettingsDuration
import java.io.Serializable

@kotlinx.serialization.Serializable
class QLDashboardBehaviorSettings: Serializable {
    var id: String = ""
    var frequency: String? = null
    var duration: QLBehaviorSettingsDuration? = null
}
