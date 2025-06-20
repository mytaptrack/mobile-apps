package com.mytaptrack.models

import com.mytaptrack.models.types.AbcCollection

interface IMttBehavior {
    val isAbc: Boolean
    val isIntensity: Boolean
    val durationOn: Boolean
    val order: Int
    val title: String
    val isDuration: Boolean
    val abc: AbcCollection?
    var antecedent: String
    var consequence: String
    var intensity: Int?
    val maxIntensity: Int
    val id: String

    fun trackEvent()
    fun click(): Boolean
    fun setOnTrackingComplete(handler: () -> Unit)
    fun setDurationAndAbc(duration: Boolean, abc: AbcCollection?)
}
