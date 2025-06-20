package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class QLActivity {
    var startTime: String = ""
    var endTime: String = ""
    var title: String = ""
    var comments: String? = null
    var id: String? = null
    var timezone: String? = null

    constructor(startTime: String, endTime: String, title: String, comments: String? = null, id: String? = null, timezone: String? = null) {
        this.startTime = startTime
        this.endTime = endTime
        this.title = title
        this.comments = comments
        this.id = id
        this.timezone = timezone
    }
}
