package com.mytaptrack.models.graphql.note

import kotlinx.serialization.Serializable

@Serializable
class QLStudentNoteSource {
    var id: String = ""
    var name: String = ""
    var type: QLStudentNoteSourceType = QLStudentNoteSourceType.app

    constructor(id: String, name: String, type: QLStudentNoteSourceType) {
        this.id = id
        this.name = name
        this.type = type
    }
}