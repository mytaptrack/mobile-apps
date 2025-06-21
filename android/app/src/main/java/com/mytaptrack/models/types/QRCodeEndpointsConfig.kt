package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class QRCodeEndpointsConfig {
    var http: String = ""
    var key: String = ""
    var authConfig: String = ""

    constructor() {}
    constructor(http: String, key: String, authConfig: String) {
        this.http = http
        this.key = key
        this.authConfig = authConfig
    }
}
