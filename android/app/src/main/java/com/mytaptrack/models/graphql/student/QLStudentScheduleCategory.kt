package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLStudentScheduleCategory: Serializable {
    var name: String = ""
    var schedules: Array<QLStudentSchedule> = arrayOf()
}