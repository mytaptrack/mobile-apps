package com.mytaptrack.models.apis

import android.content.Context
import com.amplifyframework.api.aws.GsonVariablesSerializer
import com.amplifyframework.api.graphql.SimpleGraphQLRequest
import com.amplifyframework.core.Amplify
import com.mytaptrack.models.graphql.QLUser
import com.mytaptrack.models.graphql.note.QLStudentNote
import com.mytaptrack.models.graphql.report.QLReportAnyData
import com.mytaptrack.models.graphql.report.QLReportDataAbcInput
import com.mytaptrack.models.graphql.report.QLReportDataInput
import com.mytaptrack.models.graphql.report.ReportDataSourceInput
import com.mytaptrack.models.graphql.student.QLStudent
import com.mytaptrack.models.graphql.student.QLStudentInput
import com.mytaptrack.models.graphql.student.QLStudentSummary
import kotlinx.serialization.Serializable
import java.text.SimpleDateFormat
import java.util.Collections
import java.util.concurrent.CompletableFuture

@Serializable
class GetUserQueryModel {
    var getUser: QLUser = QLUser()
}

@Serializable
class GetStudentsQueryModel {
    var getStudents: Array<QLStudentSummary> = arrayOf()
}

@Serializable
class GetStudentQueryModel {
    var getStudent: QLStudent? = null
}

@Serializable
class UpdateStudentModel {
    var updateStudent: QLStudent? = null
}

@Serializable
class UpdateNotesModel {
    var updateNotes: QLStudentNote? = null
}

@Serializable
class UpdateDataInReportModel {
    var updateDataInReport: QLReportAnyData? = null
}

class QLClient {
    companion object {
        private const val TAG = "GraphQLClient"
        private var _instance: QLClient? = null

        fun getInstance(): QLClient {
            if(_instance == null) {
                _instance = QLClient()
            }
            return _instance!!
        }
    }

    var context: Context? = null

    fun getUser(): QLUser {
        val document = (
                """
        query getUser {
            getUser {
                id
                firstName
                lastName
                name
                email
                state
                zip
                terms
                majorFeatures {
                    license
                    behaviorTracking
                    serviceTracking
                    tracking
                    manage
                }
            }
        }
        """.trimIndent()
                )

        val result = this.query<GetUserQueryModel>(GetUserQueryModel::class.java, document)
        return result.get().getUser
    }

    fun getStudents(): Array<QLStudentSummary> {
        val document = (
                """
        query getStudents(${'$'}params: getStudentsParams = { behavior: true }) {
          getStudents(params: ${'$'}params) {
            lastTracked
            studentId
            details {
              firstName
              lastName
              nickname
              schoolId
              tags {
                tag
                type
              }
            }
            tracking {
              service
              behavior
            }
            behaviors {
              id
              name
              isDuration
              daytime
              trackAbc
              intensity
            }
            abc {
              antecedents
              consequences
            }
          }
        }
        """.trimIndent()
                )

        val result = this.query<GetStudentsQueryModel>(GetStudentsQueryModel::class.java, document)
        return result.get().getStudents
    }

    fun getStudent(studentId: String): QLStudent? {
        val document = (
                """
        query getStudent(${'$'}studentId: String!) {
            getStudent(studentId: ${'$'}studentId) {
                studentId
                license
                licenseDetails {
                    fullYear
                    flexible
                    services
                    transferable
                    expiration
                }
                schoolStudentId
                details {
                    firstName
                    lastName
                    nickname
                    schoolId
                }
                lastTracked
                lastUpdateDate
                archived
                milestones {
                    date
                    description
                    title
                }
                abc {
                    name
                    tags
                    antecedents
                    consequences
                    overwrite
                }
                intensity
                absences {
                    start
                    end
                    note
                }
                behaviors {
                    baseline
                    daytime
                    desc
                    id
                    trackAbc
                    intensity
                    isArchived
                    isDuration
                    name
                    managed
                    requireResponse
                }
                responses {
                    baseline
                    daytime
                    desc
                    id
                    trackAbc
                    isArchived
                    isDuration
                    name
                    managed
                    requireResponse
                }
                services {
                    id
                    name
                    startDate
                    endDate
                    desc
                    measurementUnit
                    period
                    durationRounding
                    isDuration
                    isArchived
                    target
                    goals {
                        trackGoalPercent
                        goalTargets {
                            name
                            startAt
                            goal
                        }
                    }
                    detailedTargets {
                        date
                        target
                        groupId
                        type
                    }
                    modifications
                    currentBalance
                    lastUpdateDate
                }
                futureExclusions
                restrictions {
                    info
                    data
                    schedules
                    devices
                    team
                    comments
                    behavior
                    behaviors
                    abc
                    milestones
                    reports
                    notifications
                    reportsOverride
                    transferLicense
                    documents
                    service
                    services
                    serviceData
                    serviceGoals
                    serviceSchedule
                }
                scheduleCategories {
                    name
                    schedules {
                        activities {
                            startTime
                            endTime
                            title
                            comments
                            id
                            timezone
                        }
                        name
                        applyDays
                        startDate
                        deleted
                    }
                }
                features {
                    abc
                    appGroups
                    behaviorTargets
                    behaviorTracking
                    browserTracking
                    dashboard
                    devices
                    duration
                    displayTags {
                        order
                        tagName
                    }
                    documents
                    download
                    emailTextNotifications
                    free
                    intervalWBaseline
                    manageResponses
                    manageStudentTemplates
                    manage
                    notifications
                    personal
                    response
                    supportChanges
                    schedule
                    serviceProgress
                    serviceTracking
                    snapshot
                    snapshotConfig {
                        low
                        medium
                        high
                        measurements {
                            name
                            order
                        }
                    }
                }

                notifications {
                    epoch
                    behaviorId
                }
            }
        }
        """.trimIndent()
                )

        val result = this.query<GetStudentQueryModel>(GetStudentQueryModel::class.java, document, Collections.singletonMap("studentId", studentId))
        return result.get().getStudent
    }

    fun updateStudent(student: QLStudentInput): QLStudent? {
        val document = (
                """
        mutation updateStudent(${'$'}student: StudentInput!) {
            updateStudent(student: ${'$'}student) {
                studentId
                license
                licenseDetails {
                    fullYear
                    flexible
                    services
                    transferable
                    expiration
                }
                schoolStudentId
                details {
                    firstName
                    lastName
                    nickname
                    schoolId
                }
                lastTracked
                lastUpdateDate
                archived
                milestones {
                    date
                    description
                    title
                }
                abc {
                    name
                    tags
                    antecedents
                    consequences
                    overwrite
                }
                absences {
                    start
                    end
                    note
                }
                behaviors {
                    baseline
                    daytime
                    desc
                    id
                    trackAbc
                    isArchived
                    isDuration
                    name
                    managed
                    requireResponse
                }
                responses {
                    baseline
                    daytime
                    desc
                    id
                    trackAbc
                    isArchived
                    isDuration
                    name
                    managed
                    requireResponse
                }
                services {
                    id
                    name
                    startDate
                    endDate
                    desc
                    measurementUnit
                    period
                    durationRounding
                    isDuration
                    isArchived
                    target
                    goals {
                        trackGoalPercent
                        goalTargets {
                            name
                            startAt
                            goal
                        }
                    }
                    detailedTargets {
                        date
                        target
                        groupId
                        type
                    }
                    modifications
                    currentBalance
                    lastUpdateDate
                }
                futureExclusions
                restrictions {
                    info
                    data
                    schedules
                    devices
                    team
                    comments
                    behavior
                    behaviors
                    abc
                    milestones
                    reports
                    notifications
                    reportsOverride
                    transferLicense
                    documents
                    service
                    services
                    serviceData
                    serviceGoals
                    serviceSchedule
                }
                scheduleCategories {
                    name
                    schedules {
                        activities {
                            startTime
                            endTime
                            title
                            comments
                            id
                            timezone
                        }
                        name
                        applyDays
                        startDate
                        deleted
                    }
                }
                features {
                    abc
                    appGroups
                    behaviorTargets
                    behaviorTracking
                    browserTracking
                    dashboard
                    devices
                    duration
                    displayTags {
                        order
                        tagName
                    }
                    documents
                    download
                    emailTextNotifications
                    free
                    intervalWBaseline
                    manageResponses
                    manageStudentTemplates
                    manage
                    notifications
                    personal
                    response
                    supportChanges
                    schedule
                    serviceProgress
                    serviceTracking
                    snapshot
                    snapshotConfig {
                        low
                        medium
                        high
                        measurements {
                            name
                            order
                        }
                    }
                }

                notifications {
                    epoch
                    behaviorId
                }
            }
        }
        """.trimIndent()
                )

        val result = this.query<UpdateStudentModel>(UpdateStudentModel::class.java, document, Collections.singletonMap("student", student))
        return result.get().updateStudent
    }

    private fun appendNote(message: QLStudentNote): Boolean {
        val query = """
        mutation updateNotes(${'$'}input: StudentNoteInput!) {
            updateNotes(input: ${'$'}input) {
                studentId
                noteId
                noteDate
                note
                dateEpoc
                date
                product
                source {
                    id
                    name
                    type
                }
            }
        }
        """

        val result = handleMutate<UpdateNotesModel>(UpdateNotesModel::class.java, query, Collections.singletonMap("input", message))
        return result.get().updateNotes != null
    }

    private fun trackEvent(studentId: String, data: QLReportDataInput): Boolean {
        val query = """
        mutation updateDataInReport(${'$'}studentId: String!, ${'$'}data: ReportDataInput!) {
          updateDataInReport(studentId: ${'$'}studentId, data: ${'$'}data) {
            dateEpoc
            behavior
            service
            reported
            score
            isManual
            source {
                device
                rater
            }
            deleted {
                date
                by
            }
            abc {
                a
                c
            }
            intensity
            duration
            notStopped
            modifications
          }
        }
        """
        val variables: MutableMap<String, Any> = HashMap()
        variables["studentId"] = studentId
        data.source = null
        variables["data"] = data

        val retval = handleMutate<UpdateDataInReportModel>(
            UpdateDataInReportModel::class.java,
            query,
            variables
        )

        return retval.get().updateDataInReport != null
    }

    private fun <T> query(resultType: java.lang.reflect.Type, document: String, params: Map<String, Any>? = null): CompletableFuture<T> {
        val query = if(params != null) SimpleGraphQLRequest<T>(document, params, resultType, GsonVariablesSerializer()) else SimpleGraphQLRequest<T>(document, resultType, GsonVariablesSerializer())

        val future = CompletableFuture<T>()
        Thread {
            Amplify.API.query(query, {
                if (it.hasErrors()) {
                    future.completeExceptionally(Exception(it.errors.joinToString { e -> e.message }))
                } else if (it.hasData()) {
                    context.run {
                        future.complete(it.data)
                    }
                } else {
                    context.run {
                        future.complete(null)
                    }
                }
            }, {
                println("Error: " + it.message + " cause: " + it.cause?.message)
                future.completeExceptionally(it)
            })
        }.start()

        return future
    }

    private fun <T> handleMutate(resultType: java.lang.reflect.Type, document: String, params: Map<String, Any>? = null): CompletableFuture<T> {
        val query = if(params != null) SimpleGraphQLRequest<T>(document, params, resultType, GsonVariablesSerializer()) else SimpleGraphQLRequest<T>(document, resultType, GsonVariablesSerializer())

        val future = CompletableFuture<T>()

        Thread {
            Amplify.API.query(query, {
                if (it.hasErrors()) {
                    future.completeExceptionally(Exception(it.errors.joinToString { e -> e.message }))
                } else if (it.hasData()) {
                    context.run {
                        future.complete(it.data)
                    }
                } else {
                    context.run {
                        future.complete(null)
                    }
                }
            }, {
                println("Error: " + it.message + " cause: " + it.cause?.message)
                future.completeExceptionally(it)
            })
        }.start()

        return future
    }

    fun displatchMessage(message: IMessageQueueItem, dateParser: SimpleDateFormat): Boolean {
        if(message.note != null) {
            return appendNote(message.note!!)
        } else {
            val date = dateParser.parse(message.date)
            val duration: Int? = if (message.endTime != null) (dateParser.parse(message.endTime!!)!!.time - date!!.time).toInt() else null
            var abc: QLReportDataAbcInput? = null
            if(message.antecedent != null || message.consequence != null) {
                abc = QLReportDataAbcInput(message.antecedent ?: "", message.consequence ?: "")
            }
            val source = ReportDataSourceInput("app", message.deviceId)
            return trackEvent(message.token, QLReportDataInput(date!!.time, message.behaviorId, message.serviceId, true, 0, false, source, null, abc, null, duration, false, null, null, false ))
        }
    }
}