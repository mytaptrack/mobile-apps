package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class QLTrackableTargetMeasurement {
    var name: String = ""
    var value: Int = 0
}
