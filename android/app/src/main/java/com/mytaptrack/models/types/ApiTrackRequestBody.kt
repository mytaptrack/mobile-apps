package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class ApiTrackRequestBody {
    var deviceId: String? = null
    var token: String? = null
    var date: String? = null
    var timezone: String? = null
    var behaviorId: String? = null
    var antecedent: String? = null
    var consequence: String? = null
    var remove: Boolean? = null

    constructor() {
    }

    constructor(
        deviceId: String?,
        token: String?,
        date: String?,
        timezone: String?,
        behaviorId: String?,
        antecedent: String?,
        consequence: String?,
        remove: Boolean?) {
        this.deviceId = deviceId;
        this.token = token;
        this.date = date;
        this.timezone = timezone;
        this.behaviorId = behaviorId;
        this.antecedent = antecedent;
        this.consequence = consequence;
        this.remove = remove;
    }
}

@Serializable
class ApiNoteRequestBody {
    var deviceId: String? = null
    var token: String? = null
    var date: String? = null
    var timezone: String? = null
    var notes: String? = null
    var remove: Boolean? = null

    constructor(
        deviceId: String?,
        token: String?,
        date: String?,
        timezone: String?,
        notes: String?,
        remove: Boolean?) {
        this.deviceId = deviceId;
        this.token = token;
        this.date = date;
        this.timezone = timezone;
        this.notes = notes;
        this.remove = remove;
    }
}