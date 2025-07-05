//
//  QrCodeView.swift
//  IOS
//
//  Created by Nikody Keating on 12/13/22.
//

import SwiftUI
import CodeScanner

extension Notification.Name {
    static let onCompleteNotification = Notification.Name("onCancel")
}

struct QrCodeView: View {
    var tracking: TrackingTargets;
    var onComplete: () -> Void;
    var body: some View {
        VStack {
            Text("Scan mytaptrack® QRCode")
                .font(.system(size:20))
            CodeScannerView(codeTypes: [.qr], simulatedData: "This is some data") { result in
                var data: Array<String> = [];
                _ = result.map { item in
                    data.append(item.string);
                }
                print("QR data \(data)");
                self.tracking.addToken(tokenUrl: data.joined());
                self.onComplete();
            }
            Button("Cancel") {
                self.onComplete();
            }.frame(height: 50)
        }
    }
    init(onComplete: @escaping () -> Void) {
        self.onComplete = onComplete;
        self.tracking = TrackingTargets.Instance();
    }
}

struct QrCodeView_Previews: PreviewProvider {
    static var previews: some View {
        QrCodeView {
            
        }
    }
}
