//
//  ModificationSelectItem.swift
//  mytaptrack
//
//  Created by System Admin on 6/15/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import SwiftUI

struct ModificationSelectItem: View {
    @ObservedObject var tracking: TrackingTargets
    @ObservedObject var item: MttServiceModification
    var body: some View {
        HStack {
            Text(item.name)
                .font(.system(size: tracking.textSize - 2))
            Spacer()
            if(item.used) {
                Image(systemName: "checkmark")
            }
        }.contentShape(Rectangle())
            .onTapGesture {
            print("Clicked", item.name)
            item.used = !item.used
        }
    }
    
    init(_ value: MttServiceModification) {
        item = value
        tracking = TrackingTargets.Instance()
    }
}

struct SelectItem_Previews: PreviewProvider {
    static var previews: some View {
        let item = MttServiceModification("Test", false)
        ModificationSelectItem(item)
    }
}
