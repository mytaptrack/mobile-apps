//
//  PostTrackWorkflow.swift
//  mytaptrack
//
//  Created by Nikody Keating on 11/1/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import SwiftUI
import AudioToolbox

struct PostTrackWorkflow: View {
    @State var behavior: IMttBehavior
    @State var steps: [String]
    @State var nextEnabledStates: [Bool]
    @State var onStep: Int
    
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            if(getCurrentStep() == "Intensity") {
                Spacer()
                IntensityPrompt(behavior: behavior, max: behavior.maxIntensity)
                    .transition(.slide)
                    .padding()
                Spacer()
            } else if (getCurrentStep() == "Antecedent") {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Antecedent Selection:")
                        .font(.system(size: 28))
                        .transition(.slide)
                    
                    VStack {
                        SelectionList(behavior.abc!.antecedents, { v in
                            behavior.antecedent = v
                            nextEnabledStates[onStep] = behavior.antecedent != ""
                        })
                    }
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else if (getCurrentStep() == "Consequence") {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Consequence Selection:")
                        .font(.system(size: 28))
                    
                    SelectionList(behavior.abc!.consequences, { v in
                        self.behavior.consequence = v
                        nextEnabledStates[onStep] = behavior.consequence != ""
                    })
                }
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                Spacer()
                if(behavior.antecedent != "") {
                    SizedText("Antecedent: \(behavior.antecedent)", size: .label)
                        .onTapGesture {
                            withAnimation {
                                self.onStep -= 1
                            }
                        }
                }
            }
            Spacer()
            HStack {
                Spacer()
                if (getPreviousStep() == "Cancel") {
                    Button(action: {
                        dismiss()
                    }) {
                        SizedText("Cancel", size: .label)
                            .foregroundColor(Color.red)
                    }
                } else {
                    Button(action: {
                        onStep -= 1
                    }) {
                        Image(systemName: "chevron.left")
                            .foregroundColor(Color.red)
                        SizedText("Back", size: .label)
                            .foregroundColor(Color.red)
                    }
                }
                Spacer()
                if (getNextStep() == "Complete") {
                    Button(action: {
                        AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate));
                        self.behavior.trackEvent()
                        dismiss()
                    }) {
                        SizedText("Complete", size: .label)
                    }
                } else {
                    Button(action: {
                        onStep += 1
                    }) {
                        SizedText("Next", size: .label)
                    }
                }
                Spacer()
            }.padding(EdgeInsets(top: 20, leading: 0, bottom: 0, trailing: 0))
        }
    }
    
    init(behavior: IMttBehavior) {
        self.behavior = behavior
        var stepBuilder: [String] = []
        var nextStepsBuilder: [Bool] = []
        if(behavior.isIntensity) {
            print("Adding Intensity Step")
            stepBuilder.append("Intensity")
            nextStepsBuilder.append(true)
        }
        if(behavior.isAbc) {
            print("Adding Abc Step")
            stepBuilder.append("Antecedent")
            nextStepsBuilder.append(false)
            stepBuilder.append("Consequence")
            nextStepsBuilder.append(false)
        }
        self.steps = stepBuilder
        self.nextEnabledStates = nextStepsBuilder
        self.onStep = 0
    }
    
    func isNextEnabled() -> Bool {
        if(onStep < 0) {
            onStep = 0
        }
        if(onStep > nextEnabledStates.count) {
            return false
        }
        return nextEnabledStates[onStep]
    }
    func getPreviousStep() -> String {
        if(onStep < 0) {
            onStep = 0
        }
        if(onStep - 1 < 0) {
            return "Cancel"
        }
        return steps[onStep - 1]
    }
    func getNextStep() -> String {
        if(onStep < 0) {
            onStep = 0
        }
        if(onStep + 1 > steps.count - 1) {
            return "Complete"
        }
        return steps[onStep + 1]
    }
    func getCurrentStep() -> String {
        if(onStep < 0) {
            onStep = 0
        }
        if(onStep > steps.count - 1) {
            return ""
        }
        return steps[onStep]
    }
}

#Preview {
    PostTrackWorkflow(behavior: getTestBehavior())
}
