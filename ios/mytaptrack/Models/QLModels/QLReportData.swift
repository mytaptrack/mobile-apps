//
//  QLNotes.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/14/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

struct QLStudentScope: Codable {
   let service: Bool
   let behavior: Bool
}

struct ReportDataSourceInput: Codable {
    var device: String
    var rater: String
}

struct QLReportDataAbcInput: Codable {
    var a: String
    var c: String
}

struct ReportDataProgressMeasurementInput: Codable {
    var name: String
    var value: Int
}

struct QLReportDataProgressInput: Codable {
    var progress: Int
    var measurements: [ReportDataProgressMeasurementInput]
}

struct QLReportDataInput: Codable {
    var dateEpoc: Int64
    var behavior: String
    var service: String
    var reported: Bool
    var score: Int
    var isManual: Bool
    var source: ReportDataSourceInput?
    var deleted: QLDeleteDetailsInput?
    var abc: QLReportDataAbcInput
    var intensity: Int?
    var serviceProgress: QLReportDataProgressInput?
    var duration: Int
    var notStopped: Bool
    var modifications: [String]?
    var progress: QLReportDataProgressInput?
    var redoDurations: Bool
}

struct QLReportNoteResult: Codable {
    var studentId: String
    var date: String
    var notes: String
    var product: String
    var sourceType: String?
    var sourceId: String?
}

struct QLDeleteDetailsInput: Codable {
    var date: String
    var by: String
}

struct QLReportDataSource: Codable {
    var device: String
    var rater: String
}

struct QLReportDataAbc: Codable {
    var a: String
    var c: String
}

struct QLReportDataProgressMeasurement: Codable {
    var name: String
    var value: Int
}

struct QLReportDataProgress: Codable {
    var progress: Int
    var measurements: [QLReportDataProgressMeasurement]
}

struct QLReportAnyData: Codable {
    var dateEpoc: Int64
    var behavior: String?
    var service: String?
    var reported: Bool?
    var score: Int?
    var isManual: Bool?
    var source: QLReportDataSource?
    var deleted: QLDeleteDetails?
    var abc: QLReportDataAbc?
    var serviceProgress: QLReportDataProgress?
    var duration: Int?
    var notStopped: Bool?
    var modifications: [String]?
    var progress: QLReportDataProgress?
}
