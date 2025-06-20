package com.mytaptrack.models.types

import kotlinx.serialization.Serializable

@Serializable
class InflightData {
    var date: String? = null
    var antecedent: String? = null
    var consequence: String? = null
    var intensity: Int? = null

    constructor() {

    }
    constructor(date: String, antecedent: String, consequence: String, intensity: Int?) {
        this.date = date
        this.antecedent = antecedent
        this.consequence = consequence
        this.intensity = intensity
    }
}