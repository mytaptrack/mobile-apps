package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLStudentAbsence: Serializable {
    var start: Long = 0
    var end: Long = 0
    var note: String = ""
}
