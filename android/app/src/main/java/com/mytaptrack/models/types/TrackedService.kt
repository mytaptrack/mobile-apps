package com.mytaptrack.models.types;

import kotlinx.serialization.Serializable

@Serializable
public class TrackedService {
    var title: String? = null
    var id: String? = null
    var order: Int = 0

    var trackedItems: Array<String> = arrayOf()
    var percent: Boolean = false
    var modifications: Array<String> = arrayOf()
}
