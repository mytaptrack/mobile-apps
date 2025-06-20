//
//  DashboardSettings.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

enum BehaviorCalculation: String, Codable {
    case pooled = "Pooled"
    case independent = "Independent"
    case hidden = "Hidden"
}

enum CalculationType: String, Codable {
    case sum = "sum"
    case avg = "avg"
}

enum MeasurementPeriod: String, Codable {
    case week = "week"
    case month = "month"
}

enum MeasurementUnit: String, Codable {
    case minute, second
}

enum ChartType: String, Codable {
    case line, bar
}

// MARK: - Structs

struct BehaviorSettingsDuration: Codable {
    let sum: String?
    let avg: String?
    let max: String?
    let min: String?
    
    init(sum: String?, avg: String?, max: String?, min: String?) {
        self.sum = sum
        self.avg = avg
        self.max = max
        self.min = min
    }
}
struct BehaviorSettings: Codable {
    let id: String
    let frequency: String?
    let duration: BehaviorSettingsDuration?
    
    init(id: String, frequency: String?, duration: BehaviorSettingsDuration?) {
        self.id = id
        self.frequency = frequency
        self.duration = duration
    }
}

struct AntecedentSettings: Codable {
    let name: String
    let display: Bool
}

struct DashboardDeviceSettings: Codable {
    let id: String
    let name: String
    let calculation: BehaviorCalculation
}

enum SummaryScope: String, Codable {
    case auto = "Auto"
    case months = "Months"
    case weeks = "Weeks"
    case days = "Days"
}

struct VelocitySettings: Codable {
    var enabled: Bool
    var trackedEvent: String?
    
    init() {
        self.enabled = false
        self.trackedEvent = nil
    }
}

struct SummarySettings: Codable {
    var after45: SummaryScope
    var after150: SummaryScope
    var calculationType: CalculationType
    var showTargets: Bool
    var averageDays: Int
    
    init() {
        self.after45 = SummaryScope.weeks
        self.after150 = SummaryScope.months
        self.calculationType = CalculationType.avg
        self.showTargets = true
        self.averageDays = 5
    }
}

struct StudentDashboardSettings: Codable {
    var behaviors: [BehaviorSettings]
    var responses: [BehaviorSettings]
    var antecedents: [AntecedentSettings]
    var devices: [DashboardDeviceSettings]
    var velocity: VelocitySettings
    var summary: SummarySettings
    var autoExcludeDays: [Int]
    var user: Bool?
    var measurementUnit: MeasurementUnit?
    var chartType: ChartType?
    var showExcludedChartGaps: Bool?
    
    init() {
        self.behaviors = []
        self.responses = []
        self.antecedents = []
        self.devices = []
        self.velocity = VelocitySettings()
        self.summary = SummarySettings()
        self.autoExcludeDays = [0, 6]
        self.user = false
        self.measurementUnit = MeasurementUnit.minute
        self.chartType = nil
        self.showExcludedChartGaps = false
    }
}
