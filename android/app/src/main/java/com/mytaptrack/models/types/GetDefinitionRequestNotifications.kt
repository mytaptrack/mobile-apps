package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
public class GetDefinitionRequestNotifications {
    var token: String? = null
    var os: String? = null

    constructor() {

    }

    constructor(token: String) {
        this.token = token;
        this.os = "android";
    }
}