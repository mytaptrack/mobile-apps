package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
public class TrackMetadata {
    var studentName: String = ""
    var behaviorName: String? = null

    constructor() {
    }
    constructor(studentName: String, behaviorName: String?) {
        this.studentName = studentName
        this.behaviorName = behaviorName
    }
}