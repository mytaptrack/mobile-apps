package com.mytaptrack.models.graphql.student

import com.mytaptrack.models.graphql.QLTag
import kotlinx.serialization.Serializable

@Serializable
class QLStudentDetails {
    var firstName: String? = ""
    var lastName: String? = ""
    var nickname: String? = null
    var schoolId: String? = null
    var tags: Array<QLTag>? = arrayOf()
}
