package com.mytaptrack.models

class TrackingGroup(val name: String) {
    var targets: ArrayList<IMttTarget> = arrayListOf()

    fun add(value: IMttTarget) {
        targets.add(value)
    }

    fun remove(value: IMttTarget) {
        targets.remove(value)
    }
}