package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class QLTrackableTarget {
    var measurement: String? = null
    var measurements: Array<QLTrackableTargetMeasurement>? = null
    var progress: Int? = null
    var target: Int? = null
    var targetType: String? = null
}
