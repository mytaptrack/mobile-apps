package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class TrackedBehavior {
    var title: String? = null
    var id: String? = null
    var isDuration: Boolean? = null
    var durationOn: Boolean? = null
    var track: Boolean? = null
    var abc: Boolean? = null
    var intensity: Int? = null
    var order: Int? = null
    var managed: Boolean? = null

    constructor() {}
    constructor(title: String, id: String, isDuration: Boolean, durationOn: Boolean, track: Boolean, abc: Boolean, intensity: Int?, order: Int, managed: Boolean) {
        this.title = title
        this.id = id
        this.isDuration = isDuration
        this.durationOn = durationOn
        this.track = track
        this.abc = abc
        this.intensity = intensity
        this.order = order
        this.managed = managed
    }
}
