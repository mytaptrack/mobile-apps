package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
class QLActivityGroupDetails {
    var activities: Array<QLActivity> = arrayOf()
    var name: String = ""
    var applyDays: Array<Int> = arrayOf()
    var startDate: String? = null
    var deleted: Boolean? = null

    constructor(activities: Array<QLActivity>, name: String, applyDays: Array<Int>, startDate: String? = null, deleted: Boolean? = null) {
        this.activities = activities
        this.name = name
        this.applyDays = applyDays
        this.startDate = startDate
        this.deleted = deleted
    }
}
