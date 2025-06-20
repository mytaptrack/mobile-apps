package com.mytaptrack.models.graphql.student

import kotlinx.serialization.Serializable

@Serializable
enum class QLScheduleItemType(val type: String) {
    Scheduled("Scheduled"),
    Makeup("Makeup")
}

@Serializable
class QLServiceInput {
    var id: String? = null
    var name: String = ""
    var desc: String? = null
    var durationRounding: Int? = null
    var target: Int? = null
    var detailedTargets: Array<QLServiceInputDetailedTarget> = arrayOf()
    var modifications: Array<String> = arrayOf()
    var goals: QLServiceGoal = QLServiceGoal()
    var startDate: Long = 0
    var endDate: Long = 0
    var isArchived: Boolean? = null

    constructor(id: String? = null, name: String, desc: String? = null, durationRounding: Int? = null, target: Int?, detailedTargets: Array<QLServiceInputDetailedTarget>, modifications: Array<String>, goals: QLServiceGoal, startDate: Long, endDate: Long, isArchived: Boolean?) {
        this.id = id
        this.name = name
        this.desc = desc
        this.durationRounding = durationRounding
        this.target = target
        this.detailedTargets = detailedTargets
        this.modifications = modifications
        this.goals = goals
        this.startDate = startDate
        this.endDate = endDate
        this.isArchived = isArchived
    }
}
