package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class Tracking {
    var service: Boolean = false
    var behavior: Boolean = false
}

@Serializable
class QLStudentSummary {
    var studentId: String? = null
    var details: QLStudentDetails? = QLStudentDetails()
    var tracking: Tracking? = Tracking()
    var lastTracked: String? = null
//        var awaitingResponse: Bool
//    var alertCount: Int
    var behaviors: ArrayList<QLTrackable>? = arrayListOf()
    var abc: QLAbcCollection? = null
}
