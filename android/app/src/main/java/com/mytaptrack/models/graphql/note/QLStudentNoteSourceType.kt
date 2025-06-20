package com.mytaptrack.models.graphql.note

enum class QLStudentNoteSourceType(string: String) {
    user("user"),
    app("app"),
    track("track"),
    unknown("unknown")
}