package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLBehaviorSettingsDuration: Serializable {
    var sum: String? = null
    var avg: String? = null
    var max: String? = null
    var min: String? = null
    var target: Boolean? = null
}
