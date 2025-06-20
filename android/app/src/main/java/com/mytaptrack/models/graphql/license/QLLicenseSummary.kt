package com.mytaptrack.models.graphql.license

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLLicenseSummary: Serializable {
    var fullYear: Boolean = false
    var flexible: Boolean = false
    var services: Boolean = false
    var transferable: Boolean = false
    var expiration: String = ""
}
