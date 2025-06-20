//
//  QLNotes.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/16/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

enum QLStudentNoteSourceType: String, Codable {
    case user = "user"
    case app = "app"
    case track = "track"
    case unknown = "unknown"
}

struct QLStudentNoteSource: Codable {
    var id: String
    var name: String
    var type: QLStudentNoteSourceType
}
struct QLStudentNote: Codable {
    var studentId: String
    var product: String
    var noteDate: Int64
    var noteId: String
    var dateEpoc: Int64
    var note: String
    var source: QLStudentNoteSource?
    var threadId: String?
}
