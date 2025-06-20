package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLMilestone: Serializable {
    var date: String = ""
    var description: String = ""
    var title: String = ""
}
