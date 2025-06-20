package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class QLServiceInputDetailedTarget {
    var date: Long = 0
    var target: Int = 0
    var groupId: Int = 0
    var type: QLScheduleItemType = QLScheduleItemType.Scheduled

    constructor(input: QLServiceDetailedTarget) {
        date = input.date
        target = input.target
        groupId = input.groupId
        type = input.type
    }
}
