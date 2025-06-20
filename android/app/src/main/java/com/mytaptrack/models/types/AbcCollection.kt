package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class AbcCollection {
    var name: String? = null
    var tags: ArrayList<String> = arrayListOf()
    var antecedents: ArrayList<String> = arrayListOf()
    var consequences: ArrayList<String> = arrayListOf()
    var overwrite: Boolean? = null

    constructor() {}
    constructor(name: String, tags: ArrayList<String>, antecedents: ArrayList<String>, consequences: ArrayList<String>, overwrite: Boolean) {
        this.name = name
        this.tags = tags
        this.antecedents = antecedents
        this.consequences = consequences
        this.overwrite = overwrite
    }
}
