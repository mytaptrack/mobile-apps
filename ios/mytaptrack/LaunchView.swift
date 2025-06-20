//
//  LaunchView.swift
//  IOS
//
//  Created by Nikody Keating on 12/18/22.
//

import SwiftUI

struct LaunchView: View {
    var body: some View {
        VStack {
            Image("Logo")
                .resizable()
                .scaledToFit()
                .padding()
            ProgressView()
        }
    }
}

struct LaunchView_Previews: PreviewProvider {
    static var previews: some View {
        LaunchView()
    }
}
