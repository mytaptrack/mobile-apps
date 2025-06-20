//
//  SettingsQRScanView.swift
//  mytaptrack
//
//  Created by Nikody Keating on 3/31/25.
//  Copyright © 2025 mytaptrack. All rights reserved.
//

import SwiftUI
import CodeScanner

struct SettingsQRScanView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            Text("Scan mytaptrack® configuration QRCode")
                .font(.system(size:20))
            CodeScannerView(codeTypes: [.qr], simulatedData: "This is some data") { result in
                var data: Array<String> = [];
                _ = result.map { item in
                    data.append(item.string);
                }
                
                if(data.count == 0) {
                    return
                }
                
                let url = URLComponents(string: data[0])
                
                let queryParams = url?.queryItems!
                let http = queryParams!.first(where: { $0.name == "http" })?.value ?? ""
                let key = queryParams!.first(where: { $0.name == "key" })?.value ?? ""
                let graphql = queryParams!.first(where: { $0.name == "graphql" })?.value ?? ""

                print("QR data \(http), \(key), \(graphql)")
                updateEndpointsFromQRCode(https: http, graphql: graphql, apiKeyStr: key)
                dismiss()
            }
            Button("Cancel") {
                dismiss()
            }.frame(height: 50)
        }
    }
    
    init() {
    }
}

#Preview {
    SettingsQRScanView()
}
