package com.mytaptrack.models.graphql.license

import java.io.Serializable

@kotlinx.serialization.Serializable
class QLLicenseFeatures: Serializable {
    var abc: Boolean? = null
    var appGroups: Boolean? = null
    var behaviorTargets: Boolean? =  null
    var behaviorTracking: Boolean? = null
    var browserTracking: Boolean? = null
    var dashboard: Boolean? = null
    var devices: Boolean? = null
    var duration: Boolean? = null
    var displayTags: Array<QLLicenseDisplayTags>? = null
    var documents: Boolean? = null
    var download: Boolean? = null
    var emailTextNotifications: Boolean? = null
    var free: Boolean? = null
    var intervalWBaseline: Boolean? = null
    var manageResponses: Boolean? = null
    var manageStudentTemplates: Boolean? = null
    var manage: Boolean = false
    var notifications: Boolean? = null
    var personal: String? = null
    var response: Boolean?=null
    var supportChanges: Boolean? = null
    var schedule: Boolean? = null
    var serviceProgress: Boolean? = null
    var serviceTracking: Boolean? = null
    var snapshot: Boolean? = null
    var snapshotConfig: QLSnapshotConfig? = null
}