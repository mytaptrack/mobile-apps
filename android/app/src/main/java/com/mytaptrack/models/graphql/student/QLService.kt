package com.mytaptrack.models.graphql.student

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLService: Serializable {
    var id: String = ""
    var name: String = ""
    var startDate: Long = 0
    var endDate: Long = 0
    var desc: String? = null
    var measurementUnit: String? = null
    var period: String? = null
    var durationRounding: Int? = null
    var isDuration: Boolean? = null
    var isArchived: Boolean? = null
    var target: Int? = null
    var goals: QLServiceGoal? = null
    var detailedTargets: Array<QLServiceDetailedTarget> = arrayOf()
    var modifications: Array<String> = arrayOf()
    var currentBalance: Int? = null
    var lastUpdateDate: Int? = null
}
