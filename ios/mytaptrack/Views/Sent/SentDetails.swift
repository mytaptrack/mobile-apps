//
//  SentDetails.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/31/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct SentDetails: View {
    @State var item: SentMessage
    @State var studentName: String
    @State var behaviorName: String
    @State var endTime: String
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section(content: {
                    VStack {
                        TextInput("Time", text: $item.date)
                        TextInput("Student", text: $studentName)
                        TextInput("Behavior", text: $behaviorName)
                        if(endTime != "") {
                            TextInput("Timer Stopped", text: $endTime)
                        }
                        if(item.antecedent != "") {
                            TextInput("Antecedent", text: $item.antecedent)
                        }
                        if(item.consequence != "") {
                            TextInput("Antecedent", text: $item.consequence)
                        }
                        if(item.item.remove == true) {
                            Text("Removed")
                        }
                    }.padding(EdgeInsets(top: 10, leading: 10, bottom: 10, trailing: 10))
                })
                Button(action: {
                    let queueItem = item.delete()
                    Thread() {
                        while(!queueItem.sent) {
                            Thread.sleep(forTimeInterval: 1)
                        }
                        DispatchQueue.main.sync {
                            TrackingTargets.Instance().removeSentEvent(item)
                            self.dismiss()
                        }
                    }.start()
                }, label: {
                    HStack {
                        Spacer()
                        Image(systemName: "trash")
                        Text("Delete")
                        Spacer()
                    }
                })
            }
        }
    }
    
    init(_ item: SentMessage) {
        self.item = item
        studentName = item.studentName
        behaviorName = item.behaviorName
        endTime = item.item.endTime ?? ""
    }
}

#Preview {
    SentDetails(SentMessage(date: "01/01/2024 01:00:00 pm", behavior: "123", item: IMessageQueueItem(date: "01/01/2024 01:00:00 pm", deviceId: "234", timezone: TimeZone.current.identifier)))
}
