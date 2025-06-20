package com.mytaptrack.models.graphql.input

class QLDeleteNotificationInput {
    var studentId: String = ""
    var events: Array<QLDeleteNotificationEventInput> = arrayOf()
}
