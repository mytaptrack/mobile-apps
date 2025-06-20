package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
public class GetDefinitionRequest {
    var device: GetDefinitionRequestDevice? = null
    var tokens: Array<String>;
    var notifications: GetDefinitionRequestNotifications? = null

    constructor() {
        this.tokens = arrayOf()
    }
    constructor(device: GetDefinitionRequestDevice, tokens: Array<String>, notifications: GetDefinitionRequestNotifications?) {
        this.device = device
        this.tokens = tokens
        this.notifications = notifications
    }
}
