//
//  MultiSelectItem.swift
//  mytaptrack
//
//  Created by System Admin on 6/14/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import SwiftUI

struct MultiSelectItem: View {
    @State var selected = false;
    @ObservedObject var item: MttMultiTarget.MttMultiTargetSelectionItem;
    
    var body: some View {
        HStack {
            Spacer()
            if(selected) {
                Image(systemName: "checkmark")
            }
            Text(item.name)
                .font(.system(size: 20))
            Spacer()
        }.onTapGesture {
            item.toggle()
            selected = item.selected
            print("Toggling selection %b", selected)
        }
    }
    
    init(item: MttMultiTarget.MttMultiTargetSelectionItem, onChange: (_ eventItem: MttMultiTarget.MttMultiTargetSelectionItem) -> Void) {
        self.item = item;
    }
}

struct MultiSelectItem_Previews: PreviewProvider {
    static var previews: some View {
        let item = MttMultiTarget.MttMultiTargetSelectionItem(id: 0, target: MttTarget(data: TrackedTarget(token: "", name: "Name", groups: Array(), behaviors: Array<TrackedBehavior>())), onSelectionChange: { item in
            
        })
        MultiSelectItem(item: item) { eventItem in
        
        }
    }
}
