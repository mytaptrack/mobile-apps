package com.mytaptrack.models.graphql

import kotlinx.serialization.Serializable

@Serializable
class QLUserMajorFeatures {
    var license: String? = null
    var behaviorTracking: Boolean? = null
    var serviceTracking: Boolean? = null
    var tracking: Boolean? = null
    var manage: Boolean? = null
}
