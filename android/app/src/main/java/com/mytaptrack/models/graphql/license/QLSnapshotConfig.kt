package com.mytaptrack.models.graphql.license

@kotlinx.serialization.Serializable
class QLSnapshotConfig {
    var low: String = ""
    var medium: String = ""
    var high: String = ""
    var measurements: Array<QLSnapshotConfigMeasurement> = arrayOf()
}