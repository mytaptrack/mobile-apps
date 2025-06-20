package com.mytaptrack.models.graphql.note

import kotlinx.serialization.Serializable

@Serializable
class QLStudentNote {
    var studentId: String = ""
    var product: String = ""
    var noteDate: Long = 0
    var noteId: String = ""
    var dateEpoc: Long = 0
    var note: String = ""
    var source: QLStudentNoteSource? = null
    var threadId: String? = null

    constructor(studentId: String, product: String, noteDate: Long, noteId: String, dateEpoc: Long, note: String, source: QLStudentNoteSource?, threadId: String?) {
        this.studentId = studentId
        this.product = product
        this.noteDate = noteDate
        this.noteId = noteId
        this.dateEpoc = dateEpoc
        this.note = note
        this.source = source
        this.threadId = threadId
    }
}
