package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLServiceGoal: Serializable {
    var trackGoalPercent: Boolean? = null
    var goalTargets: Array<QLServiceGoalTarget>? = null
}
