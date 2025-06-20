package com.mytaptrack.models.graphql.student

import com.mytaptrack.models.graphql.QLTag
import kotlinx.serialization.Serializable

@Serializable
class QLTrackable {
    var baseline: Boolean? = null
    var daytime: Boolean? = null
    var desc: String? = null
    var id: String = ""
    var trackAbc: Boolean? = null
    var intensity: Int? = null
    var isArchived: Boolean? = null
    var isDuration: Boolean? = null
    var name: String = ""
    var managed: Boolean? = null
    var requireResponse: Boolean? = null
    var targets: Array<QLTrackableTarget>? = null
    var tags: Array<QLTag>? = null
}