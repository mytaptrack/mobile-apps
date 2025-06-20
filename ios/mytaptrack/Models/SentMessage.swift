//
//  SentItem.swift
//  IOS
//
//  Created by Nikody Keating on 12/20/22.
//

import Foundation

class SentMessage: Identifiable {
    var id: Date {
        get { return self._date }
    }
    
    var _date: Date
    var date: String
    var behaviorName: String
    var studentName: String
    var item: IMessageQueueItem
    
    var antecedent: String {
        get { return item.antecedent ?? "" }
        set { item.antecedent = newValue }
    }
    var consequence: String {
        get { return item.consequence ?? "" }
        set { item.consequence = newValue }
    }
    
    var isOutdated: Bool {
        get { return self._date.distance(to: .now) > 60 * 1000}
    }
    
    init(date: String, behavior: String, item: IMessageQueueItem) {
        let display = DateFormatter()
        display.locale = Locale(identifier: "en_US_POSIX")
        display.dateFormat = "MM/dd/yyyy hh:mm:ss a";
        
        self._date = utcDateFormatter.date(from:date) ?? Date();
        self.date = display.string(from: self._date);
        self.behaviorName = behavior;
        self.studentName = item.metadata?.studentName ?? ""
        self.item = item;
    }
    
    func delete() -> IMessageQueueItem {
        return DataSendManager.instance.removeTrackedItem(body: self.item);
    }
}
