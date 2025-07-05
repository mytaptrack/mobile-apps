//
//  DataSendManager.swift
//  mytaptrack
//
//  Created by Nikody Keating on 6/8/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation
import RNCryptor

class DataSendManager: ObservableObject {
    private var _utcDateFormatter = DateFormatter()
    
    static let _instance = DataSendManager()
    static var instance: DataSendManager {
        get { return self._instance }
        set {}
    }
    
    public let api: ApiClient = ApiClient.Instance()
    public let graphql = QLClient.getInstance()
    public var deviceId: String = "";
    public var deviceName: String = "";
    
    @Published
    private var _queue: [IMessageQueueItem] = []
    public var pendingCount: Int {
        get { return self._queue.count }
    }
    @Published
    private var _sentItems: [IMessageQueueItem] = []
    
    public var sentMessages: [IMessageQueueItem] {
        get { return self._sentItems }
    }
    
    private init() {
        // Setup timestamp generator
        self._utcDateFormatter.dateStyle = .medium;
        self._utcDateFormatter.timeStyle = .medium;
        self._utcDateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";
        self._utcDateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        
        // Get saved queue
        let apiEnc = UserDefaults.standard.string(forKey: "api-enc");
        if(apiEnc == "MTTE") {
            let serializedData = UserDefaults.standard.data(forKey: "api-pendingEvents");
            if(serializedData != nil) {
                let decoder = RNCryptor.Decryptor(password: encryptionKey);
                let data = try? decoder.decrypt(data: serializedData!);
                if(data != nil) {
                    let dataString = try? String(data: data!, encoding: String.Encoding.utf8)?.base64DecodedString()
                    let trackedItems = try? JSONDecoder().decode(Array<IMessageQueueItem>.self, from: Data(dataString!.utf8));
                    
                    if(trackedItems == nil) {
                        self._queue = [];
                    } else {
                        self._queue = trackedItems!.map { item in
                            if(item.token != nil) {
                                return ApiMessageQueueItem(date: item.date, metadata: item.metadata, deviceId: item.deviceId, token: item.token!, endTime: item.endTime, timezone: item.timezone, serviceId: item.serviceId, modifications: item.modifications, progress: item.progress, behaviorId: item.behaviorId, antecedent: item.antecedent, consequence: item.consequence, intensity: nil, note: item.note, remove: item.remove)
                            } else if (item.studentId != nil) {
                                return QLMessageQueueItem(date: item.date, dateEpoc: item.dateEpoc!, metadata: item.metadata, studentId: item.studentId!, deviceId: item.deviceId, endTime: item.endTime, timezone: item.timezone, serviceId: item.serviceId, modifications: item.modifications, progress: item.progress, behaviorId: item.behaviorId, antecedent: item.antecedent, consequence: item.consequence, note: item.note, remove: item.remove, duration: item.duration!, notStopped: item.notStopped!)
                            }
                            return item
                        }
                    }
                }
            }
        } else {
            let serializedData = UserDefaults.standard.string(forKey: "api-pendingEvents");
            if(serializedData != nil) {
                self._queue = try! JSONDecoder().decode(Array<IMessageQueueItem>.self, from: Data(from:serializedData as! Decoder));
            }
        }
        
        Task(priority: .background) {
            await self.processData()
        }
    }
    
    func processData() async {
        while(true) {
            while(self._queue.count > 0) {
                var item: IMessageQueueItem?
                DispatchQueue.main.sync {
                    item = self._queue.first
                }
                if(item != nil) {
                    var success = false
                    if(item is ApiMessageQueueItem) {
                        success = self.api.dispatchMessage(body: item as! ApiMessageQueueItem)
                    } else if (item is QLMessageQueueItem) {
                        success = await self.graphql.displatchMessage(body: item as! QLMessageQueueItem)
                    }
                    
                    if(success) {
                        item!.sent = true
                        DispatchQueue.main.sync {
                            item = self._queue.removeFirst()
                        }
                        self.savePending()
                    } else {
                        sleep(10)
                    }
                }
            }
            sleep(2)
        }
    }
    
    public func trackWithApi(token: String, behaviorId: String, abcData: TrackedInFlightData?, intensity: Int?, metadata: TrackMetadata?) {
        var date: String;
        var antecedent: String? = nil;
        var consequence: String? = nil;
        if(abcData != nil) {
            date = abcData!.date;
            antecedent = abcData!.antecedent;
            consequence = abcData!.consequence;
        } else {
            date = self._utcDateFormatter.string(from: .now);
        }
        
        let body = ApiMessageQueueItem(
            date: date,
            metadata: metadata,
            deviceId: self.deviceId,
            token: token,
            timezone: TimeZone.current.identifier,
            behaviorId: behaviorId,
            antecedent: antecedent,
            consequence: consequence,
            intensity: intensity,
            note: nil,
            remove: false
        )
        print("Making track request \(SystemConfig.Instance().http)")

        DispatchQueue.main.async {
            self._queue.append(body)
            self._sentItems.append(body)
        }
        print("trackingPending \(self._queue.count)")
        
        self.savePending()
    }
    
    public func trackWithQL(data: QLMessageQueueItem) {
        print("Making track request \(SystemConfig.Instance().http)");

        DispatchQueue.main.async {
            self._queue.append(data);
            self._sentItems.append(data);
        }
        
        print("trackingPending \(self._queue.count)");
        
        self.savePending();
    }

    public func removeTrackedItem(body: IMessageQueueItem) -> IMessageQueueItem {
        var requestBody: IMessageQueueItem? = nil
        if(body is ApiMessageQueueItem) {
            let apiBody = body as! ApiMessageQueueItem
            requestBody = ApiMessageQueueItem(
                date: body.date,
                metadata: body.metadata,
                deviceId: self.deviceId,
                token: apiBody.token!,
                timezone: TimeZone.current.identifier,
                behaviorId: body.behaviorId,
                antecedent: body.antecedent,
                consequence: body.consequence,
                intensity: body.intensity,
                note: nil,
                remove: true
            );
        } else if(body is QLMessageQueueItem) {
            let qlBody = body as! QLMessageQueueItem
            requestBody = QLMessageQueueItem(
                date: qlBody.date,
                dateEpoc: qlBody.dateEpoc!,
                metadata: qlBody.metadata,
                studentId: qlBody.studentId!,
                deviceId: qlBody.deviceId,
                endTime: qlBody.endTime,
                timezone: qlBody.timezone,
                serviceId: qlBody.serviceId,
                modifications: qlBody.modifications,
                progress: qlBody.progress,
                behaviorId: qlBody.behaviorId,
                antecedent: qlBody.antecedent,
                consequence: qlBody.consequence,
                intensity: qlBody.intensity,
                note: qlBody.note,
                remove: true)
        }
        
        if(requestBody != nil) {
            print("Removing track request \(SystemConfig.Instance().http)");
            
            self._queue.append(requestBody!);
            print("trackingPending \(self._queue.count)");
            
            self.savePending();
        }
        return requestBody!
    }
    
    public func sendNotesWithApi(token: String, product: String, notes: String) -> IMessageQueueItem {
        let time = Int64(Date.now.timeIntervalSince1970 * 1000)
        
        let body = ApiMessageQueueItem(
            date: utcDateFormatter.string(from: .now),
            metadata: nil,
            deviceId: self.deviceId,
            token: token,
            timezone: TimeZone.current.identifier,
            behaviorId: nil,
            antecedent: nil,
            consequence: nil,
            intensity: nil,
            note: QLStudentNote(studentId: token, product: product, noteDate: time, noteId: "", dateEpoc: time, note: notes, source: QLStudentNoteSource(id: deviceId, name: "", type: QLStudentNoteSourceType.app)),
            remove: true
        );

        self._queue.append(body);
        print("sendNotes \(self._queue.count)");
        
        self.savePending();
        return body
    }
    
    public func sendNotesWithQL(studentId: String, product: String, notes: String) -> IMessageQueueItem {
        let time = Int64(Date.now.timeIntervalSince1970 * 1000)
        let body = QLMessageQueueItem(
            date: utcDateFormatter.string(from: .now),
            dateEpoc: Int64(Date.now.timeIntervalSince1970 * 1000),
            metadata: nil,
            studentId: studentId,
            deviceId: self.deviceId,
            timezone: TimeZone.current.identifier,
            behaviorId: nil,
            antecedent: nil,
            consequence: nil,
            note: QLStudentNote(studentId: studentId, product: product, noteDate: time, noteId: "", dateEpoc: time, note: notes),
            remove: true
        );

        self._queue.append(body);
        print("sendNotes \(self._queue.count)");
        
        self.savePending();
        return body
    }
    
    public func formatDate(dt: Date) -> String {
        return self._utcDateFormatter.string(from: .now)
    }
    
    public func trackServiceWithApi(token: String, serviceId: String, modifications: Array<String>, progress: Array<ProgressItem>, startDate: String?, endTime: String?, metadata: TrackMetadata?) -> String {
        let date: String = startDate ?? self._utcDateFormatter.string(from: .now)
        
        let body = ApiMessageQueueItem(
            date: date,
            metadata: metadata,
            deviceId: self.deviceId,
            token: token,
            endTime: endTime,
            timezone: TimeZone.current.identifier,
            serviceId: serviceId,
            modifications: modifications,
            progress: progress,
            intensity: nil,
            note: nil,
            remove: false)
        
        print("Making track request \(SystemConfig.Instance().http)");

        self._queue.append(body);
        self._sentItems.append(body);
        print("trackingPending \(self._queue.count)");
        
        self.savePending();

        return date;
    }
    
    public func getTimeStamp() -> String {
        return self._utcDateFormatter.string(from: .now);
    }
    
    private func savePending() {
        let encodedObject = try? JSONEncoder().encode(self._queue)
        let encryptor = RNCryptor.EncryptorV3(password: encryptionKey)
        let data = encryptor.encrypt(data: (encodedObject?.base64EncodedData())!)
        UserDefaults.standard.set(data, forKey: "api-pendingEvents")
        UserDefaults.standard.set("MTTE", forKey: "api-enc")
    }
    
    func hasMessage(date: String) -> Bool {
        let result = self._queue.first { m in
            m.date == date
        }
        
        return result != nil
    }
    
    func removeMessage(message: IMessageQueueItem) {
        self._sentItems.removeAll(where: { m in
            m.id == message.id
        })
    }
}
