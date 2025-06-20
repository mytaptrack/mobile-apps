package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class AppRetrievePostResponse {
    var tokenUpdate: String? = null
    var name: String? = null
    var targets: Array<TrackedTarget> = arrayOf()
}
