package com.mytaptrack.models.graphql.report

import kotlinx.serialization.Serializable


@Serializable
class QLStudentScope {
    var service: Boolean = false
    var behavior: Boolean = true
}

@Serializable
class ReportDataSourceInput {
    var device: String = ""
    var rater: String = ""

    constructor(device: String, rater: String) {
        this.device = device
        this.rater = rater
    }
}

@Serializable
class QLReportDataAbcInput {
    var a: String = ""
    var c: String = ""

    constructor(a: String, c: String) {
        this.a = a
        this.c = c
    }
}

@Serializable
class ReportDataProgressMeasurementInput {
    var name: String = ""
    var value: Int = 0
}

@Serializable
class QLReportDataProgressInput {
    var progress: Int = 0
    var measurements: Array<ReportDataProgressMeasurementInput> = arrayOf()
}

@Serializable
class QLReportDataInput {
    var dateEpoc: Long = 0
    var behavior: String? = null
    var service: String? = null
    var reported: Boolean = false
    var score: Int = 0
    var isManual: Boolean = false
    var source: ReportDataSourceInput? = null
    var deleted: QLDeleteDetailsInput? = null
    var abc: QLReportDataAbcInput? = null
    var serviceProgress: QLReportDataProgressInput? = null
    var duration: Int? = null
    var notStopped: Boolean = false
    var modifications: Array<String>? = null
    var progress: QLReportDataProgressInput? = null
    var redoDurations: Boolean = false

    constructor(dateEpoc: Long, behavior: String?, service: String?, reported: Boolean, score: Int, isManual: Boolean, source: ReportDataSourceInput?, deleted: QLDeleteDetailsInput?, abc: QLReportDataAbcInput?, serviceProgress: QLReportDataProgressInput?, duration: Int? = null, notStopped: Boolean, modifications: Array<String>?, progress: QLReportDataProgressInput?, redoDurations: Boolean) {
        this.dateEpoc = dateEpoc
        this.behavior = behavior
        this.service = service
        this.reported = reported
        this.score = score
        this.isManual = isManual
        this.source = source
        this.deleted = deleted
        this.abc = abc
        this.serviceProgress = serviceProgress
        this.duration = duration
        this.notStopped = notStopped
        this.modifications = modifications
        this.progress = progress
        this.redoDurations = redoDurations
    }
}

@Serializable
class QLReportNoteResult {
    var studentId: String = ""
    var date: String = ""
    var notes: String = ""
    var product: String = ""
    var sourceType: String? = null
    var sourceId: String? = null
}

@Serializable
class QLDeleteDetailsInput {
    var date: String = ""
    var by: String = ""
}

@Serializable
class QLReportDataSource {
    var device: String = ""
    var rater: String = ""
}

@Serializable
class QLReportDataAbc {
    var a: String = ""
    var c: String = ""
}

@Serializable
class QLReportDataProgressMeasurement {
    var name: String = ""
    var value: Int = 0
}

@Serializable
class QLReportDataProgress {
    var progress: Int = 0
    var measurements: Array<QLReportDataProgressMeasurement> = arrayOf()
}

@Serializable
class QLDeleteDetails {
    var date: String? = null
    var by: String? = null
}

@Serializable
class QLReportAnyData {
    var dateEpoc: Long = 0
    var behavior: String? = null
    var service: String? = null
    var reported: Boolean? = null
    var score: Int? = null
    var isManual: Boolean? = null
    var source: QLReportDataSource? = null
    var deleted: QLDeleteDetails? = null
    var abc: QLReportDataAbc? = null
    var serviceProgress: QLReportDataProgress? = null
    var duration: Int? = null
    var notStopped: Boolean? = null
    var modifications: Array<String>? = null
    var progress: QLReportDataProgress? = null
}