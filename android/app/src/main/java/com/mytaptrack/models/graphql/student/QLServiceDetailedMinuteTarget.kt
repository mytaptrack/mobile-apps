package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLServiceDetailedMinuteTarget: Serializable {
    var date: Long = 0
    var target: Int = 0
    var groupId: Long = 0
    var type: String = ""
}
