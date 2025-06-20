package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLStudentSchedule: Serializable {
    var activities: ArrayList<QLStudentScheduleActivity> = arrayListOf()
    var name: String = ""
    var applyDays: ArrayList<Int> = arrayListOf()
    var startDate: String = ""
    var deleted: Boolean? = null
}
