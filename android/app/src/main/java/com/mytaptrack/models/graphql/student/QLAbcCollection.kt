package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLAbcCollection: Serializable {
    var name: String? = null
    var tags: Array<String> = arrayOf()
    var antecedents: Array<String> = arrayOf()
    var consequences: Array<String> = arrayOf()
    var overwrite: Boolean? = null
}
