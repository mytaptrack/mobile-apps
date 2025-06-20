package com.mytaptrack.models.graphql.student

import com.mytaptrack.models.graphql.license.QLLicenseSummary
import kotlinx.serialization.Serializable

@Serializable
class QLStudentLicenseSummaryInput {
    var fullYear: Boolean? = null
    var flexible: Boolean? = null
    var services: Boolean? = null
    var transferable: Boolean? = null

    constructor() {

    }
    constructor(licenseSummary: QLLicenseSummary) {
        fullYear = licenseSummary.fullYear
        flexible = licenseSummary.flexible
        services = licenseSummary.services
        transferable = licenseSummary.transferable
    }
}
