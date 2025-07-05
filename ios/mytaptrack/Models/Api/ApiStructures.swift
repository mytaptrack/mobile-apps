//
//  ApiStructures.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/9/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

struct TrackMetadata: Codable {
    var studentName: String
    var behaviorName: String
}

class NoteApiRequest: Codable {
    var token: String
    var notes: String
    var deviceId: String
    var date: String
    var timezone: String
    
    init(token: String, notes: String, deviceId: String, date: String, timezone: String) {
        self.token = token
        self.notes = notes
        self.deviceId = deviceId
        self.date = date
        self.timezone = timezone
    }
}

class IMessageQueueItem: Identifiable, Codable, ObservableObject {
    var date: String
    var metadata: TrackMetadata?
    var deviceId: String
    var endTime: String?
    var timezone: String
    var serviceId: String?
    var modifications: Array<String>?
    var progress: Array<ProgressItem>?
    var behaviorId: String?
    var antecedent: String?
    var consequence: String?
    var intensity: Int?
    var note: QLStudentNote?
    var remove: Bool?
    @Published
    var sent: Bool
    var token: String? = nil
    var studentId: String? = nil
    var dateEpoc: Int64? = nil
    var duration: Int? = nil
    var notStopped: Bool? = nil
    
    enum CodingKeys: String, CodingKey {
        case date
        case metadata
        case deviceId
        case endTime
        case timezone
        case serviceId
        case modifications
        case progress
        case behaviorId
        case antecedent
        case consequence
        case note
        case remove
        case token
        case studentId
        case dateEpoc
        case duration
        case notStopped
        case intensity
    }

    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        date = try container.decode(String.self, forKey: .date)
        metadata = try container.decode(TrackMetadata.self, forKey: .metadata)
        deviceId = try container.decode(String.self, forKey: .deviceId)
        endTime = try container.decodeIfPresent(String.self, forKey: .endTime)
        timezone = try container.decode(String.self, forKey: .timezone)
        serviceId = try container.decodeIfPresent(String.self, forKey: .serviceId)
        modifications = try container.decodeIfPresent(Array<String>.self, forKey: .modifications)
        progress = try container.decodeIfPresent(Array<ProgressItem>.self, forKey: .progress)
        behaviorId = try container.decodeIfPresent(String.self, forKey: .behaviorId)
        antecedent = try container.decodeIfPresent(String.self, forKey: .antecedent)
        consequence = try container.decodeIfPresent(String.self, forKey: .consequence)
        note = try container.decodeIfPresent(QLStudentNote.self, forKey: .note)
        remove = try container.decodeIfPresent(Bool.self, forKey: .remove)
        sent = false
        token = try container.decodeIfPresent(String.self, forKey: .token)
        studentId = try container.decodeIfPresent(String.self, forKey: .studentId)
        dateEpoc = try container.decodeIfPresent(Int64.self, forKey: .dateEpoc)
        duration = try container.decodeIfPresent(Int.self, forKey: .duration)
        notStopped = try container.decodeIfPresent(Bool.self, forKey: .notStopped)
        intensity = try container.decodeIfPresent(Int.self, forKey: .intensity)
    }
    init(date: String, metadata: TrackMetadata? = nil, deviceId: String, endTime: String? = nil, timezone: String, serviceId: String? = nil, modifications: Array<String>? = nil, progress: Array<ProgressItem>? = nil, behaviorId: String? = nil, antecedent: String? = nil, consequence: String? = nil, intensity: Int? = nil, note: QLStudentNote? = nil, remove: Bool? = nil) {
        self.date = date
        self.metadata = metadata
        self.deviceId = deviceId
        self.endTime = endTime
        self.timezone = timezone
        self.serviceId = serviceId
        self.modifications = modifications
        self.progress = progress
        self.behaviorId = behaviorId
        self.antecedent = antecedent
        self.consequence = consequence
        self.note = note
        self.remove = remove
        self.intensity = intensity
        sent = false
    }
}

class ApiMessageQueueItem: IMessageQueueItem {
    init(date: String, metadata: TrackMetadata? = nil, deviceId: String, token: String, endTime: String? = nil, timezone: String, serviceId: String? = nil, modifications: Array<String>? = nil, progress: Array<ProgressItem>? = nil, behaviorId: String? = nil, antecedent: String? = nil, consequence: String? = nil, intensity: Int? = nil, note: QLStudentNote? = nil, remove: Bool? = nil) {
        super.init(date: date, metadata: metadata, deviceId: deviceId, timezone: timezone, serviceId: serviceId, modifications: modifications, progress: progress, behaviorId: behaviorId, antecedent: antecedent, consequence: consequence, intensity: intensity, note: note, remove: remove)
        
        self.token = token
    }
    
    
    required init(from decoder: any Decoder) throws {
        fatalError("init(from:) has not been implemented")
    }
}

class QLMessageQueueItem: IMessageQueueItem {
    init(date: String, dateEpoc: Int64, metadata: TrackMetadata? = nil, studentId: String, deviceId: String, endTime: String? = nil, timezone: String, serviceId: String? = nil, modifications: Array<String>? = nil, progress: Array<ProgressItem>? = nil, behaviorId: String? = nil, antecedent: String? = nil, consequence: String? = nil, intensity: Int? = nil, note: QLStudentNote? = nil, remove: Bool? = nil, duration: Int = 0, notStopped: Bool = false) {
        
        super.init(date: date, metadata: metadata, deviceId: deviceId, timezone: timezone, serviceId: serviceId, modifications: modifications, progress: progress, behaviorId: behaviorId, antecedent: antecedent, consequence: consequence, intensity: intensity, note: note, remove: remove)
        
        self.studentId = studentId
        self.dateEpoc = dateEpoc
        self.duration = duration
        self.notStopped = notStopped
    }
    
    required init(from decoder: any Decoder) throws {
        fatalError("init(from:) has not been implemented")
    }
}

class QRCodeEndpointsConfig: Codable {
    var http: String = ""
    var key: String = ""
    var authConfig: String = ""
    var graphql: String = ""

    init(http: String, key: String, authConfig: String) {
        self.http = http
        self.key = key
        self.authConfig = authConfig
    }
}
