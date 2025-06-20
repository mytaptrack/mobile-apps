package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLServiceGoalTarget: Serializable {
    var name: String = ""
    var startAt: Int = 0
    var goal: Int = 0
}
