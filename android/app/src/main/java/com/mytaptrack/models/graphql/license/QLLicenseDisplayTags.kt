package com.mytaptrack.models.graphql.license

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLLicenseDisplayTags: Serializable {
    var order: Int = 0
   var tagName: String = ""
}