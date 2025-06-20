//
//  SizedText.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/28/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

enum TextSize {
    case details
    case label
    case title
    case subtitle
}

struct SizedText: View {
    var size: Double
    var text: String
    var icon: String?
    var body: some View {
        HStack {
            if(icon != nil) {
                Image(systemName: icon!)
            }
            Text(text)
                .font(.system(size: TrackingTargets.Instance().textSize * size))
        }
    }
    
    init(_ text: String, size: TextSize, icon: String? = nil) {
        self.text = text
        self.icon = icon
        
        if (size == .title) {
            self.size = 1.2
        } else if(size == .subtitle) {
            self.size = 1.1
        } else {
            self.size = 1
        }
    }
}

#Preview {
    SizedText("Test Text", size: .title)
}
