//
//  QLQueries.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/7/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation
import Amplify

class QLQueries {
    static func updateNote(input: QLStudentNote) -> GraphQLRequest<QLStudentNote> {
        let query = """
        mutation updateNotes($input: StudentNoteInput!) {
            updateNotes(input: $input) {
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
        let encoder = JSONEncoder()
        let dataEncoded = try! encoder.encode(input)
        let dataJSON = try! JSONSerialization.jsonObject(with: dataEncoded, options: [])
        print("Data: \(dataJSON)")
        return GraphQLRequest<QLStudentNote>(document: query, variables: ["input": dataJSON], responseType: QLStudentNote.self, decodePath: "updateNotes")
    }
    static func trackEvent(studentId: String, data: QLReportDataInput) -> GraphQLRequest<QLReportAnyData> {
        let query = """
        mutation updateDataInReport($studentId: String!, $data: ReportDataInput!) {
          updateDataInReport(studentId: $studentId, data: $data) {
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
            duration
            notStopped
            modifications
          }
        }
        """
        
        let encoder = JSONEncoder()
        let dataEncoded = try! encoder.encode(data)
        let dataJSON = try! JSONSerialization.jsonObject(with: dataEncoded, options: [])
        
        return GraphQLRequest<QLReportAnyData>(document: query, variables: ["studentId": studentId, "data": dataJSON], responseType: QLReportAnyData.self, decodePath: "updateDataInReport")
    }
    static func getStudents(_ behavior: Bool, _ service: Bool) -> GraphQLRequest<[QLStudentSummary]> {
        let query = """
            query getStudents($params: getStudentsParams = { behavior: true, trackable: true }) {
              getStudents(params: $params) {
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
        """
        
        return GraphQLRequest<[QLStudentSummary]>(document: query, responseType: Array<QLStudentSummary>.self, decodePath: "getStudents")
    }
    
    static func getUser() -> GraphQLRequest<QLUser> {
        let query = """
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
        """
        return GraphQLRequest<QLUser>(document: query, responseType: QLUser.self, decodePath: "getUser")
    }
    
    static func getLicenses(licenses: [String]) -> GraphQLRequest<[QLLicenseDetails]> {
        let query = """
        query getLicenses($licenses: [String]!) {
            getLicenses(licenses: $licenses) {
                abcCollections {
                    name
                    tags
                    antecedents
                    consequences
                    overwrite
                }
                customer
                emailDomain
                expiration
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
                license
                multiCount
                appLimit
                serviceCount
                serviceUsed
                singleCount
                singleUsed
                start
            }
        }
        """
        let encoder = JSONEncoder()
        let dataEncoded = try! encoder.encode(licenses)
        let dataJSON = try! JSONSerialization.jsonObject(with: dataEncoded, options: [])
        
        return GraphQLRequest<[QLLicenseDetails]>(document: query, variables: ["licenses": dataJSON], responseType: [QLLicenseDetails].self, decodePath: "getLicenses")
    }
    
    static func updateStudent(student: QLStudentInput) -> GraphQLRequest<QLStudent> {
        let query = """
        mutation updateStudent($student: StudentInput!) {
            updateStudent(student: $student) {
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
        """
        
        let encoder = JSONEncoder()
        let dataEncoded = try! encoder.encode(student)
        let dataJSON = try! JSONSerialization.jsonObject(with: dataEncoded, options: [])
        
        return GraphQLRequest<QLStudent>(document: query, variables: ["student" : dataJSON], responseType: QLStudent.self, decodePath: "updateStudent")
    }
    static func getStudent(studentId: String) -> GraphQLRequest<QLStudent> {
        let query = """
        query getStudent($studentId: String!) {
            getStudent(studentId: $studentId) {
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
        """
        return GraphQLRequest<QLStudent>(document: query, variables: ["studentId" : studentId], responseType: QLStudent.self, decodePath: "getStudent")
    }
}
