package com.mytaptrack.models.graphql.student

@kotlinx.serialization.Serializable
class QLStudentNotification {
    var epoch: Long = 0
    var behaviorId: String = ""
}