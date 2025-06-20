package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
public class GetDefinitionRequestDevice {
    var id: String = ""
    var name: String = ""
    var version: Int? = null

    constructor() {
    }
    constructor(id: String, name: String, version: Int = 3) {
        this.id = id
        this.name = name
        this.version = version
    }
}
