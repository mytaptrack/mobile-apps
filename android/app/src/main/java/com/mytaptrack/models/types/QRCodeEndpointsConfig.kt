package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class QRCodeEndpointsConfig {
    var http: String = ""
    var key: String = ""
    var graphql: String = ""

    constructor() {}
    constructor(http: String, key: String, graphql: String) {
        this.http = http
        this.key = key
        this.graphql = graphql
    }
}
