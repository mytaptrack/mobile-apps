package com.mytaptrack.models.graphql

import kotlinx.serialization.Serializable

@Serializable
class QLUser {
    var id: String? = null
    var firstName: String? = null
    var lastName: String? = null
    var name: String? = null
    var email: String? = null
    var state: String? = null
    var zip: String? = null
    var terms: String? = null
    var majorFeatures: QLUserMajorFeatures? = null
}
