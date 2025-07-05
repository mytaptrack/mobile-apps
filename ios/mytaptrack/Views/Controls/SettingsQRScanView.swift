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
    @State private var isScanning = true
    @State private var errorMessage = ""
    @State private var showError = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Scan mytaptrack® configuration QRCode")
                .font(.system(size: 20))
                .multilineTextAlignment(.center)
            
            if showError {
                VStack(spacing: 10) {
                    Text("Invalid QR Code")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text(errorMessage)
                        .font(.body)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                    
                    Button("Try Again") {
                        resetScanning()
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
            }
            
            if isScanning {
                CodeScannerView(
                    codeTypes: [.qr],
                    simulatedData: "This is some data",
                    completion: handleScan
                )
            }
            
            Button("Cancel") {
                dismiss()
            }
            .frame(height: 50)
        }
        .padding()
    }
    
    private func handleScan(result: Result<ScanResult, ScanError>) {
        isScanning = false
        
        switch result {
        case .success(let scanResult):
            let scannedData = scanResult.string
            processQRCode(scannedData)
            
        case .failure(let error):
            showScanError("Scanning failed: \(error.localizedDescription)")
        }
    }
    
    private func processQRCode(_ data: String) {
        // Store the original configuration state
        let originalHttp = SystemConfig.Instance().http
        
        // Attempt to load the configuration
        SystemConfig.Instance().loadFromUrl(data)
        
        // Check if the configuration was successfully loaded
        if SystemConfig.Instance().http != "" && SystemConfig.Instance().http != originalHttp {
            // Configuration loaded successfully, dismiss the view
            DispatchQueue.main.async {
                dismiss()
            }
        } else {
            // Invalid QR code - show error and allow retry
            showScanError("This QR code does not contain valid mytaptrack® configuration data. Please scan a valid configuration QR code.")
        }
    }
    
    private func showScanError(_ message: String) {
        errorMessage = message
        showError = true
    }
    
    private func resetScanning() {
        showError = false
        errorMessage = ""
        isScanning = true
    }
    
    init() {
    }
}

#Preview {
    SettingsQRScanView()
}