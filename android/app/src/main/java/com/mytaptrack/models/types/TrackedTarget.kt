package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class TrackedTarget {
    var token: String? = null
    var name: String? = null
    var groups: Array<String> = arrayOf()
    var abc: AbcCollection? = null
    var behaviors: Array<TrackedBehavior> = arrayOf()
//    var services: Array<TrackedService>? = arrayOf()

    constructor() {}
    constructor(token: String, name: String, groups: Array<String>, abc: AbcCollection, behaviors: Array<TrackedBehavior>) {
        this.token = token
        this.name = name
        this.groups = groups
        this.abc = abc
        this.behaviors = behaviors
    }
}

