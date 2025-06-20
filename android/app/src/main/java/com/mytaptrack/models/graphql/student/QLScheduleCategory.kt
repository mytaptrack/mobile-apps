package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class QLScheduleCategory {
    var name: String = ""
    var schedules: Array<QLActivityGroupDetails> = arrayOf()
}
