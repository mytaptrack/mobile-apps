package com.mytaptrack.models.graphql.input

import com.mytaptrack.models.graphql.input.StudentRestrictionsInput

class UserSummaryStudentInput {
    var studentId: String = ""
    var restrictions: StudentRestrictionsInput = StudentRestrictionsInput()
    var deleted: Boolean? = null
    var behaviors: Boolean = false
    var services: Boolean = false
    var teamStatus: String? = null
}