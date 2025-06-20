//
//  IntensityPrompt.swift
//  mytaptrack
//
//  Created by Nikody Keating on 10/31/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI

struct IntensityPrompt: View {
    var max: Double
    @State var intensity = 1.0
    @State var behavior: IMttBehavior
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            Rectangle()
                .fill(LinearGradient(gradient: Gradient(colors: [.blue, .yellow, .red]), startPoint: .leading, endPoint: .trailing))
                .frame(height: 20)
            Slider(value: $intensity, in: 1...max, step: 1)
            .onTapGesture { spot in
                intensity = (spot.x / UIScreen.main.bounds.width * (max - 1)).rounded() + 1
                if(intensity > max) {
                    intensity = max
                } else if (intensity < 1) {
                    intensity = 1
                }
            }
            .onChange(of: intensity) {
                behavior.intensity = Int(intensity)
            }
            SizedText("Intensity \(Int(intensity))", size: .label)
        }
    }
    
    init(behavior: IMttBehavior, max: Int) {
        self.behavior = behavior
        self.max = Double(max)
    }
}

func getTestBehavior() -> IMttBehavior {
    let targets = TrackingTargets()
    _ = targets.loadDemo()
    let student = targets.items[0]
    let behavior = student.behaviors[0]
    var ants: [String] = []
    for i in 0...30 {
        ants.append("A\(i)")
    }
    behavior.setDurationAndAbc(duration: false, intensity: 5, abc: AbcCollection(antecedents: ants, consequences: ["C1","C2","C3"]))
    return behavior
}

#Preview {
    IntensityPrompt(behavior: getTestBehavior(), max: 5)
}
