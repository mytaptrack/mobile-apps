//
//  ApiClient.swift
//  IOS
//
//  Created by Nikody Keating on 12/10/22.
//

import Foundation
import OSLog
import Network

let qrCodeEndpoints = UserDefaults.standard.dictionary(forKey: "QRCodeEndpoints") as? [String: String] ?? [:]

var endpointSet = qrCodeEndpoints["isSet"] == "true"
func isEndpointSet() -> Bool {
    return SystemConfig.Instance().isConfigured
}

extension Bundle {
    var releaseVersionNumber: Double {
        return Double((infoDictionary?["CFBundleShortVersionString"] as! String as String )) ?? 0.0
    }
    var buildVersionNumber: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
}

struct AbcCollection: Decodable {
    var name: String?
    var tags: Array<String>?
    var antecedents: Array<String>
    var consequences: Array<String>
    var overwrite: Bool?
}

struct TrackedBehavior: Decodable {
    var title: String
    var id: String
    var isDuration: Bool?
    var durationOn: Bool?
    var track: Bool?
    var abc: Bool?
    var intensity: Int?
    var order: Int
    var managed: Bool?
}

struct TrackedService: Decodable {
    var title: String
    var id: String
    var order: Int?
    
    var trackedItems: Array<String>? = nil
    var percent: Bool? = nil
    var modifications: Array<String>? = nil
}

class TrackedTarget: Decodable, ObservableObject {
    var token: String
    var name: String
    var groups: Array<String>
    var abc: AbcCollection? = nil
    var behaviors: Array<TrackedBehavior>
    var services: Array<TrackedService>? = nil
    var userStudent: Bool?
    
    init(token: String, name: String, groups: Array<String>, abc: AbcCollection? = nil, behaviors: Array<TrackedBehavior>, services: Array<TrackedService>? = nil, userStudent: Bool? = nil) {
        self.token = token
        self.name = name
        self.groups = groups
        self.abc = abc
        self.behaviors = behaviors
        self.services = services
        self.userStudent = userStudent
    }
    
    enum CodingKeys: CodingKey {
        case token
        case name
        case groups
        case abc
        case behaviors
        case services
        case userStudent
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.token = try container.decode(String.self, forKey: .token)
        self.name = try container.decode(String.self, forKey: .name)
        self.groups = try container.decode([String].self, forKey: .groups)
        self.abc = try container.decodeIfPresent(AbcCollection.self, forKey: .abc)
        self.behaviors = try container.decode([TrackedBehavior].self, forKey: .behaviors)
        self.services = try container.decodeIfPresent([TrackedService].self, forKey: .services)
        self.userStudent = try container.decodeIfPresent(Bool.self, forKey: .userStudent)
    }
}

struct AppRetrievePostResponse: Decodable {
    var tokenUpdate: String
    var name: String
    var targets: Array<TrackedTarget>
}

struct TrackedInFlightData {
    var date: String
    var antecedent: String
    var consequence: String
    var intensity: Int?
}

struct ProgressItem: Codable {
    var name: String
    var value: Int
}

struct GetDefinitionRequestDevice : Codable {
    var id: String
    var name: String
    var version: Double
}
struct GetDefinitionRequestNotifications : Codable {
    var token: String;
    var os: String;
}
struct GetDefinitionRequest : Codable {
    var device: GetDefinitionRequestDevice;
    var tokens: Array<String>;
    var notifications: GetDefinitionRequestNotifications;
};

class ApiClient: ObservableObject {
    private static var instance = ApiClient();
    private static var success = false
    
    class func Instance() -> ApiClient {
        return instance;
    }
    
    private var utcDateFormatter = DateFormatter()
    public var systemSetupGroup: DispatchGroup;
    public var token: String;
    public var deviceId: String = "";
    public var deviceName: String = "";
    public var onMessageUpdate: () -> Void
    private let _monitor = NWPathMonitor()
    private var _connected = false
    
    private init() {
        self.token = "";
        self.systemSetupGroup = DispatchGroup();
        self.systemSetupGroup.enter();
        
        self.utcDateFormatter.dateStyle = .medium;
        self.utcDateFormatter.timeStyle = .medium;
        self.utcDateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";
        
        // The default timeZone on DateFormatter is the device’s
        // local time zone. Set timeZone to UTC to get UTC time.
        self.utcDateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        self.onMessageUpdate = {};
        
        if _monitor.currentPath.status == .satisfied {
            _connected = true
        } else {
            _connected = false
        }
        
        _monitor.pathUpdateHandler = { path in
            if(path.status == .satisfied) {
                self._connected = true
            } else {
                self._connected = false
            }
        }
        _monitor.start(queue: DispatchQueue.main)
    }
    
    func getSystemSettings() -> String? {
        print("Getting server configurations")
        
        if(self.deviceId == "") {
            self.systemSetupGroup.wait()
        }
        
        let url = URL(string: SystemConfig.Instance().http + "/auth/config")
        var request = URLRequest(url: url!)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(SystemConfig.Instance().apiKey, forHTTPHeaderField: "x-api-key")
        
        var retval: String? = nil
        let session = URLSession.shared
        
        let group = DispatchGroup();
        group.enter()
        print("Executing request");
        let task = session.dataTask(with: request) { (data, response, error) in
            guard error == nil else {
                print("Definition caused an error \(String(describing: error?.localizedDescription))")
                group.leave()
                return
            }
            
            let response = response as! HTTPURLResponse
            if(response.statusCode != 200) {
                print("URL Status not successful \(String(response.statusCode))")
                group.leave();
                return
            }
            
            guard let data = data else {
                print("Definition could not be retrieved")
                group.leave();
                return
            }
            
            print("Response obtained")
            //create json object from data
            retval = String(decoding: data, as: UTF8.self);
            print("Response: \(retval!)");
            
            group.leave();
        };
        
        print("Waiting for response")
        task.resume();
        group.wait();
        
        return retval
    }
    
    public func getDefinition(tokens: Array<String>) -> AppRetrievePostResponse? {
        print("Getting definitions from tokens")
        
        if(self.deviceId == "") {
            self.systemSetupGroup.wait()
        }
        
        print("Constructing message")
        let jsonBodyDict = GetDefinitionRequest(device: GetDefinitionRequestDevice(id: self.deviceId, name: self.deviceName, version: Bundle.main.releaseVersionNumber), tokens: tokens,
                                                notifications: GetDefinitionRequestNotifications(token: self.token, os: "ios")
        );
        let jsonEncoder = JSONEncoder()
        print("Serializing message")
        let body = try! jsonEncoder.encode(jsonBodyDict)
        print("Body \(String(decoding: body, as: UTF8.self))")
        
        print("Constructing request")
        let url = URL(string: SystemConfig.Instance().http + "/v3/app")
        var request = URLRequest(url: url!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(SystemConfig.Instance().apiKey, forHTTPHeaderField: "x-api-key")
        request.httpBody = body
        
        var retval: AppRetrievePostResponse? = nil
        let session = URLSession.shared
        
        let group = DispatchGroup();
        group.enter()
        var hasError = false
        print("Executing request");
        let task = session.dataTask(with: request) { (data, response, error) in
            guard error == nil else {
                print("Definition caused an error \(String(describing: error?.localizedDescription))")
                hasError = true
                group.leave()
                return
            }
            
            let response = response as! HTTPURLResponse
            if(response.statusCode != 200) {
                print("URL Status not successful \(String(response.statusCode))")
                hasError = true
                group.leave();
                return
            }
            
            guard let data = data else {
                print("Definition could not be retrieved")
                hasError = true
                group.leave();
                return
            }
            
            print("Response obtained")
            //create json object from data
            let body = String(decoding: data, as: UTF8.self);
            print("Response: \(body)");
            let jsonDecoder = JSONDecoder();
            jsonDecoder.keyDecodingStrategy = .useDefaultKeys;
            retval = body.decode()
            
            let userSettings = UserDefaults.standard
            userSettings.setValue(body.encrypt(), forKey: "GraphQL.getDefinitionEnc")
            
            group.leave();
        };
        
        print("Waiting for response")
        task.resume();
        group.wait();
        print("Response returned \(String(describing: retval))");
        
        if(hasError) {
            let userSettings = UserDefaults.standard
            let defaultRet = userSettings.string(forKey: "GraphQL.getDefinitionEnc")
            if(defaultRet == nil) {
                return nil
            }
            let decryptedData = defaultRet?.decrypt()
            if(decryptedData == nil) {
                return nil
            }
            return decryptedData!.decode() ?? nil
        }
        
        return retval;
    }
    
    public func remove(token: String) {
        if(_connected == false) {
            return
        }
        
        let body = GetDefinitionRequest(
            device: GetDefinitionRequestDevice(
                id: self.deviceId,
                name: self.deviceName,
                version: Bundle.main.releaseVersionNumber
            ),
            tokens: [token],
            notifications: GetDefinitionRequestNotifications(
                token: self.token,
                os: "ios"
            )
        );
        
        
        let jsonEncoder = JSONEncoder();
        let url = URL(string: SystemConfig.Instance().http + "/app");
        var request = URLRequest(url: url!);
        request.httpMethod = "DELETE";
        request.setValue("application/json", forHTTPHeaderField: "Content-Type");
        request.setValue("application/json", forHTTPHeaderField: "Accept");
        request.setValue(SystemConfig.Instance().apiKey, forHTTPHeaderField: "x-api-key");
        request.httpBody = try! jsonEncoder.encode(body);
        
        let session = URLSession.shared
        let task = session.dataTask(with: request as URLRequest, completionHandler: { data, response, error in
            
            guard error == nil else {
                return
            }
            
            do {
                
            }
        });
        
        task.resume();
    }
    
    public func dispatchMessage(body: ApiMessageQueueItem) -> Bool {
        if(body.note != nil) {
            return self.sendNotesRequest(body: body)
        } else {
            return self.sendTrackRequest(body: body)
        }
    }
    
    public func sendTrackRequest(body: ApiMessageQueueItem) -> Bool {
        if(_connected == false) {
            return false
        }
        
        let messageBody = ApiMessageQueueItem(
            date: body.date,
            deviceId: self.deviceId,
            token: body.token!,
            endTime: body.date,
            timezone: body.timezone,
            serviceId: body.serviceId,
            modifications: body.modifications,
            progress: body.progress,
            behaviorId: body.behaviorId,
            antecedent: body.antecedent,
            consequence: body.consequence,
            intensity: body.intensity,
            remove: body.remove
        );
        let jsonEncoder = JSONEncoder()
        let requestBody = try! jsonEncoder.encode(messageBody)
        
        let url = URL(string: SystemConfig.Instance().http + "/app")
        var request = URLRequest(url: url!)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(SystemConfig.Instance().apiKey, forHTTPHeaderField: "x-api-key")
        request.httpBody = requestBody
        print("Body \(String(decoding: requestBody, as: UTF8.self))")
        
        var success: Bool? = nil
        let session = URLSession.shared
        let task = session.dataTask(with: request as URLRequest, completionHandler: { data, response, error in
            guard error == nil else {
                print("Error recieved on http call");
                success = false
                return
            }
            
            let response = response as! HTTPURLResponse
            if(response.statusCode != 200) {
                print("URL Status not successful \(String(response.statusCode))")
                success = false
                return
            }
            
            success = true
        });
        
        task.resume()
        for _ in 1...100 {
            Thread.sleep(forTimeInterval: .milliseconds(200))
            if(success != nil) {
                break
            }
        }
        if(success == nil) {
            task.cancel()
            return false
        }
        return success!
    }
    
    private func sendNotesRequest(body: ApiMessageQueueItem) -> Bool {
        if(_connected == false) {
            return false
        }
        let jsonEncoder = JSONEncoder()
        let requestBody = try! jsonEncoder.encode(NoteApiRequest(token: body.token!, notes: body.note!.note, deviceId: deviceId, date: body.date, timezone: body.timezone))
        
        print("Calling notes api")
        let url = URL(string: "\(SystemConfig.Instance().http)/app/notes")
        
        var request = URLRequest(url: url!)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(SystemConfig.Instance().apiKey, forHTTPHeaderField: "x-api-key")
        request.httpBody = requestBody
        
        let session = URLSession.shared
        var success: Bool? = nil
        let task = session.dataTask(with: request as URLRequest, completionHandler: { data, response, error in
            
            guard error == nil else {
                print("Error recieved on http call");
                success = false
                return;
            }
            
            let response = response as! HTTPURLResponse
            if(response.statusCode != 200) {
                print("URL Status not successful \(String(response.statusCode))")
                success = false
                return
            }
            
            do {
                success = true
            }
        })
        
        task.resume()
        for _ in 1...100 {
            Thread.sleep(forTimeInterval: .milliseconds(200))
            if(success != nil) {
                break
            }
        }
        if(success == nil) {
            task.cancel()
            return false
        }
        return success!
    }

}
