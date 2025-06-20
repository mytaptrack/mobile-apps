//
//  SentItem.swift
//  IOS
//
//  Created by Nikody Keating on 12/20/22.
//

import SwiftUI

struct SentItem: View {
    @State var item: SentMessage;
    @State var expanded: Bool = false;
    var tracking = TrackingTargets.Instance()
    var onDelete: () -> Void
    
    var degrees: Double {
        get {
            if(self.expanded) {
                return 90.0;
            }
            return 0.0;
        }
    }
    
    var body: some View {
        VStack {
            HStack {
                HStack {
                    Image(systemName: "greaterthan")
                        .rotationEffect(Angle(degrees: self.degrees))
                    Text(self.item.date)
                    Text(" - ")
                    Text(self.item.behaviorName)
                    Spacer()
                }.onTapGesture {
                    withAnimation {
                        self.expanded = !self.expanded;
                    }
                }
                Image(systemName: "minus.circle.fill")
                    .onTapGesture {
                        print("Deleting tracked event");
                        _ = self.item.delete()
                        self.tracking.cleanUpEvents()
                    }
            }
            if(self.expanded) {
                VStack {
                    VStack(alignment: .leading) {
                        Text("Student: \(self.item.item.metadata?.studentName ?? "")")
                        Text("Behavior: \(self.item.item.metadata?.behaviorName ?? "")")
                        if(self.item.item.antecedent != nil) {
                            Text("Antecedent: \(self.item.item.antecedent ?? "")")
                            Text("Consequence: \(self.item.item.consequence ?? "")")
                        }
                    }
                    Button {
                        print("Deleting tracked event");
                        _ = self.item.delete()
                        self.tracking.cleanUpEvents()
                    } label: {
                        Image(systemName: "trash.fill")
                        Text("Delete")
                            .font(.system(size:20))
                    }
                }.transition(.move(edge: .trailing))
            }
        }
    }
    
    init(item: SentMessage, _ onDelete: @escaping () -> Void) {
        self.item = item;
        self.onDelete = onDelete;
    }
}

struct SentItem_Previews: PreviewProvider {
    static var previews: some View {
        SentItem(item: SentMessage(date:"2022-12-21T00:28:08.437Z", behavior: "Behavior Name", item: ApiMessageQueueItem(date: "2022-12-21T00:28:08.437Z", deviceId: "123", token: "456", timezone: "Pacific"))) {
            
        }
    }
}
