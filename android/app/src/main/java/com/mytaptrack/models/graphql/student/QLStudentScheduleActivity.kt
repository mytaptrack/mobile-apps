package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLStudentScheduleActivity: Serializable {
    var startTime: String = ""
    var endTime: String? = null
    var title: String = ""
    var comments: String = ""
    var id: String = ""
    var timezone: String = ""
}
