//
//  SentItemSummary.swift
//  mytaptrack
//
//  Created by Nikody Keating on 10/30/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct SentItemSummary: View {
    var message: SentMessage
    var body: some View {
        HStack {
            SizedText("\(message.date) - \(message.studentName) - \(message.behaviorName)", size: .details)
        }
    }
    
    init(message: SentMessage) {
        self.message = message
    }
}

#Preview {
    SentItemSummary(message: SentMessage(date: .init(), behavior: "Behavior Name", item: IMessageQueueItem(date: .init(), metadata: TrackMetadata(studentName: "Student name", behaviorName: "Behavior name"), deviceId: "", endTime: "", timezone: "")))
}
