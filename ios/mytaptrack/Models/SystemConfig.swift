//
//  SystemConfig.swift
//  mytaptrack
//
//  Created by Nikody Keating on 7/4/25.
//  Copyright © 2025 mytaptrack. All rights reserved.
//

import Foundation
import Amplify

class SystemConfig {
    private static var instance: SystemConfig? = nil;
    class func Instance() -> SystemConfig {
        if instance == nil {
            instance = SystemConfig();
        }
        return instance!;
    }
    
    private var config: QRCodeEndpointsConfig? = nil
    var http: String {
        get { return config?.http ?? "" }
    }
    var apiKey: String {
        get { return config?.key ?? "" }
    }
    var graphql: String {
        get { return config?.graphql ?? "" }
    }
    var isConfigured: Bool {
        get { return config != nil }
    }
    var amplifyConfigured: Bool = false
    
    private init() {
        let configString = UserDefaults.standard.string(forKey: "config")
        if(configString != nil) {
            config = try? JSONDecoder().decode(QRCodeEndpointsConfig.self, from: configString!.data(using: .utf8)!)
            if(config != nil) {
                loadConfig()
            }
        }
    }
    
    public func loadFromUrl(_ urlString: String) {
        let url = URLComponents(string: urlString)
        
        let queryParams = url?.queryItems!
        let tempConfig = QRCodeEndpointsConfig(http: queryParams!.first(where: { $0.name == "http" })?.value ?? "", key: queryParams!.first(where: { $0.name == "key" })?.value ?? "", authConfig: queryParams!.first(where: { $0.name == "graphql" })?.value ?? "")
        
        if(tempConfig.http != "" && tempConfig.key != "") {
            tempConfig.authConfig = ApiClient.Instance().getSystemSettings() ?? ""
            
            config = tempConfig
            loadConfig()
            
            let jsonOutput = String(data: try! JSONEncoder().encode(config!), encoding: .utf8)
            UserDefaults.standard.set(jsonOutput, forKey: "config")
        }
    }
    
    public func loadConfig() {
        if(config?.authConfig != "" && amplifyConfigured) {
            do {
                let amplifyConfig = try JSONDecoder().decode(AmplifyConfiguration.self, from: config!.authConfig.data(using: .utf8)!)
                try Amplify.configure(amplifyConfig)
                amplifyConfigured = true
            } catch {
                print("Error processing amplify config \(error)")
            }
        }
    }
}
