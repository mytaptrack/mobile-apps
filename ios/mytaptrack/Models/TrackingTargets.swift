//
//  Tracking.swift
//  IOS
//
//  Created by Nikody Keating on 12/10/22.
//

import Foundation

class TrackingTargets: ObservableObject {
    private static var instance = TrackingTargets();
    class func Instance() -> TrackingTargets {
        return instance;
    }

    private var _dataListeners: Array<(_ data: Array<MttTarget>) -> Void> = [];
    private let _studentService: QLClient
    
    public var studentService: QLClient {
        get { return self._studentService }
        set { }
    }
    
    public var user: MttUser = MttUser()
    
    @Published
    private var _data: Array<MttTarget> = []
    private var _tempData: [MttTarget] = []
    private var _alertParams: String = ""
    private var _attempt: Int = 0
    private var _lastLoad: Date? = nil
    private var _forceReload: Bool = false
    private var _intervalPrompt: Bool = false
    private var _intervalSound: Bool = false
    private var _intervalVibrate: Bool = false
    private var _intervalDuration: Int = 0
    private var _intervalDurationType: String = ""
    private var _onEventsChange: () -> Void = {}
    
    @Published
    private var _textSize: CGFloat = 20
    
    @Published
    private var _realTimeTracking: Bool = true
    
    var realTimeTracking: Bool {
        get { return _realTimeTracking }
        set {
            _realTimeTracking = newValue
            UserDefaults.standard.set(newValue, forKey: "realTimeTracking")
        }
    }
    
    @Published
    private var _selectedId: Int? = nil
    private var _groups: Array<TrackingGroup> = []
    @Published
    private var _pushNotifications: Array<String> = []
    
    @Published
    private var _name: String = ""
    public var name: String {
        get { return self._name; }
    }
    
    @Published
    private var _multiSelect: MttMultiTarget? = nil;
    
    public var pushNotifications: Array<String> {
        get { return self._pushNotifications; }
    }
    
    @Published
    public var loaded: Bool = false;
    
    @Published
    public var intervalStartTime: Date? = nil;

    public init() {
        self._studentService = QLClient.getInstance(user: self.user)
        let api = ApiClient.Instance();
        api.onMessageUpdate = {
            self.cleanUpEvents();
        };
    }

    public var textSize: CGFloat {
        get { return self._textSize }
        set {
            self._textSize = newValue
            UserDefaults.standard.setValue(newValue, forKey: "textSize")
        }
    }
    
    public var items: Array<MttTarget> {
        get { return self._data; }
        set {}
    }
    public var intervalPrompt : Bool {
        get {
            return self._intervalPrompt;
        }
        set {
            self._intervalPrompt = newValue;
            print("Setting interval prompt in storage");
            UserDefaults.standard.setValue(newValue, forKey: "intervalPrompt");
        }
    }
    public var intervalSound: Bool {
        get { return self._intervalSound; }
        set {
            self._intervalSound = newValue;
            UserDefaults.standard.setValue(newValue, forKey: "intervalSound");
        }
    }
    public var intervalVibrate: Bool {
        get { return self._intervalVibrate; }
        set {
            self._intervalVibrate = newValue;
            UserDefaults.standard.setValue(newValue, forKey: "intervalVibrate");
        }
    }
    public var intervalDuration: Int {
        get { return self._intervalDuration; }
        set {
            self._intervalDuration = newValue;
            UserDefaults.standard.setValue(newValue, forKey: "intervalDuration");
        }
    }
    public var intervalDurationStr: String {
        get {
            if(self._intervalDuration == 0) {
                return "";
            }
            return "\(self._intervalDuration)";
        }
    }
    public var intervalDurationType: String {
        get {
            if(self._intervalDurationType == "") {
                return "sec"
            }
            return self._intervalDurationType
        }
        set {
            self._intervalDurationType = newValue;
            UserDefaults.standard.setValue(newValue, forKey: "intervalDurationType")
        }
    }
    
    @Published
    private var _sentEvents: Array<SentMessage> = [];
    public var sentEvents: Array<SentMessage> {
        get { return self._sentEvents; }
        set { 
            self._sentEvents = newValue
        }
    }

    public var selectedId: Int? {
        get { return self._selectedId; }
        set { self._selectedId = newValue; }
    }
    public var selected: MttTarget? {
        get {
            if(self._multiSelect != nil) {
                return self._multiSelect;
            }
            let index = self._data.firstIndex(where: { target in
                return target.localId == self._selectedId;
            });
            if(index == nil) {
                return nil;
            }
            let retval = self._data[index!];
            return retval
        }
        set {
            self._selectedId = newValue?.localId;
        }
    }

    public func addListener(listener: @escaping (_ data: Array<MttTarget>) -> Void) {
        self._dataListeners.append(listener);
        listener(self._data);
    }
    private func notifyListeners() {
        print("Notifying listeners \(self._dataListeners.count)");
        self._dataListeners.forEach { listener in
            listener(self._data);
        };
    }
    public func reload() async throws {
        print("Reload");
        if(self._lastLoad == nil || Date.now.timeIntervalSince1970 - self._lastLoad!.timeIntervalSince1970 > 5 ) {
            self._lastLoad = Date.now;
            print("Reloading targets");
            try await self.load(true);
        }
    }
    
    private func loadBehavior(name: String, id: String, order: Int) -> TrackedBehavior {
        return TrackedBehavior(title: name, id: id, isDuration: false, durationOn: false, track: true, abc: false, order: order, managed: false)
    }
    private func loadService(_ name: String, _ id: Int, _ trackedItems: Array<String>, _ modifications: Array<String>) -> TrackedService {
        return TrackedService(title: name, id: "S\(id)", order: id, trackedItems: trackedItems, percent: false, modifications: modifications)
    }
    public func loadDemo() -> Bool {
        self._name = "Test Name"
        var behaviorList1 = Array<TrackedBehavior>()
        behaviorList1.append(loadBehavior(name: "Distracted", id: "1", order: 1))
        behaviorList1.append(loadBehavior(name: "Peer Collaboration", id: "2", order: 2))
        var serviceList1 = Array<TrackedService>()
        serviceList1.append(loadService("Response to Intervention (RTI)", 1, Array(["Correct Answer", "Incorrect Answer"]), Array(["Fidget Toy", "Breaks"])))
        serviceList1.append(loadService("Occupational Therapy", 2, Array(["Legibility Errors"]), Array(["Adaptive Equipment", "Visual Supports","Sensory Breaks"])))
        
        var behaviorList2 = Array<TrackedBehavior>()
        behaviorList2.append(loadBehavior(name: "Aggression", id: String(6), order: 1))
        behaviorList2.append(loadBehavior(name: "Tardiness/Absenteeism", id: String(7), order: 2))
        var serviceList2 = Array<TrackedService>()
        serviceList2.append(loadService("Response to Intervention (RTI)", 1, Array(["Correct Answer", "Incorrect Answer"]), Array(["Fidget Toy", "Breaks"])))

        let schedules = [
            ActivityGroup(userId: "123", id: "123", details: ActivityGroupDetails(activities: [
                Activity(startTime: "9:00 AM", endTime: "10:00 AM", title: "Reading", id: "123"),
                Activity(startTime: "10:05 AM", endTime: "11:00 AM", title: "Writing", id: "234")
            ], name: "Schedule A", applyDays: [1,3,5]), version: 1),
            ActivityGroup(userId: "123", id: "234", details: ActivityGroupDetails(activities: [
                Activity(startTime: "9:10 AM", endTime: "10:10 AM", title: "Math", id: "123"),
                Activity(startTime: "10:15 AM", endTime: "11:10 AM", title: "Science", id: "2334")
            ], name: "Schedule B", applyDays: [2, 4]), version: 1)
        ]

        self._data = [
            MttTarget(data: TrackedTarget(token: "Does not exist", name: "Jack Brady", groups: [], abc: AbcCollection(name: "Default", tags: [], antecedents: ["Antecedent 1","Antecedent 2","Antecedent 3"], consequences: ["Consequence 1","Consequence 2"], overwrite: false), behaviors: behaviorList1, services: serviceList1), schedules: schedules),
            MttTarget(data: TrackedTarget(token: "Does not exist 2", name: "Shannon Duke", groups: [], abc: AbcCollection(name: "Default", tags: [], antecedents: ["Antecedent 1","Antecedent 2","Antecedent 3"], consequences: ["Consequence 1","Consequence 2"], overwrite: false), behaviors: behaviorList2, services: serviceList2, userStudent: true), schedules: schedules)
        ];
        self._selectedId = self._data[0].localId;
        
        self.loaded = true;
        
        return true
    }
    
    func appendTarget(r: MttTarget) async {
        DispatchQueue.main.sync {
            print("Finding target \(r.name)");
            let itemIndex = self._tempData.firstIndex { val in
                val.name == r.name
            };
            var item: MttTarget = r;
            if(itemIndex != nil) {
                item = self._tempData[itemIndex!];
                print("Setting behaviors");
                item.behaviors = r.behaviors;
                item.abc = r.abc;
                item.groups = r.groups;
            } else {
                print("Adding new item");
                r.onRemove = { item in
                    self._data.removeAll { obj in
                        obj.token == item.token
                    }
                };
                
                self._tempData.append(item);
            }
            
            if(item.groups.count == 0) {
                item.groups = ["Default"];
            }
            
            self._groups.forEach { eg in
                if(item.groups.firstIndex(where: { val in
                    val == eg.name
                }) == nil && eg.targets.firstIndex(where: { mttTarget in
                    mttTarget.localId == item.localId
                }) != nil) {
                    let index = eg.targets.firstIndex(where: { mttTarget in
                        mttTarget.localId == item.localId
                    });
                    if(index != nil) {
                        eg.targets.remove(at: index!);
                    }
                }
            }
            
            item.groups.forEach { groupName in
                let groupIndex = self._groups.firstIndex(where: { val in
                    val.name == groupName
                });
                var group: TrackingGroup;
                if(groupIndex == nil) {
                    group = TrackingGroup(name: groupName);
                    print("Adding group \(groupName)");
                    self._groups.append(group);
                } else {
                    group = self._groups[groupIndex!];
                }
                let groupItemIndex = group.targets.firstIndex { val in
                    val.localId == item.localId
                };
                if(groupItemIndex == nil) {
                    group.add(val: item);
                }
            }
        }
    }

    public func load(_ reload: Bool? = false) async throws {
        if (SystemConfig.Instance().isConfigured == false) {
            self._data = [];
            self.loaded = true
            self.notifyListeners();
            return
        }
        print("Loading targets");
        let api = ApiClient.Instance();
        var itemData: Array<String>?;
        let userSettings = UserDefaults.standard;

        DispatchQueue.main.sync {
            self._intervalPrompt = userSettings.bool(forKey: "intervalPrompt")
            print("Interval prompt \(self._intervalPrompt)")
            self._intervalSound = userSettings.bool(forKey: "intervalSound")
            self._intervalVibrate = userSettings.bool(forKey: "intervalVibrate")
            self._intervalDuration = userSettings.integer(forKey: "intervalDuration")
            if(self._intervalDuration == 0) {
                self._intervalDuration = 30
            }
            
            self._realTimeTracking = (userSettings.value(forKey: "realTimeTracking") as? Bool) ?? true
        }
        
        itemData = userSettings.array(forKey: "tracking-targets") as? Array<String> ?? nil;
        if(itemData == nil) {
            let stringItemData = userSettings.string(forKey: "tracking-targets");
            if(stringItemData != nil) {
                print("tracking data is string \(String(describing: stringItemData))");
            }
        }
        print("itemData \(String(describing: itemData))");

        if(ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1") {
            if(true) {
                var behaviorList = Array<TrackedBehavior>()
                for i in 0...50 {
                    behaviorList.append(TrackedBehavior(title: "Distracted \(i)", id: "123", isDuration: false, durationOn: false, track: true, abc: true, order: 1, managed: false))
                }
                self._data = [
                    MttTarget(data: TrackedTarget(token: "Does not exist", name: "Jack Brady", groups: [], abc: AbcCollection(name: "Default", tags: [], antecedents: ["Antecedent 1","Antecedent 2","Antecedent 3"], consequences: ["Consequence 1","Consequence 2"], overwrite: false), behaviors: behaviorList)),
                    MttTarget(data: TrackedTarget(token: "Does not exist 2", name: "Brandy Rail", groups: [], abc: AbcCollection(name: "Default", tags: [], antecedents: ["Antecedent 1","Antecedent 2","Antecedent 3"], consequences: ["Consequence 1","Consequence 2"], overwrite: false), behaviors: behaviorList, userStudent: true))
                ];
                self._selectedId = self._data[0].localId;
                self.loaded = true;
                return;
            }
        }
        itemData = []
        print("Stored Data \(itemData!.count)");

        DispatchQueue.main.sync {
            print("Getting details from MTT");
            self._textSize = CGFloat(userSettings.float(forKey: "textSize"))
            if(self._textSize == 0) {
                self._textSize = 20
            }
        }
        let appResults = api.getDefinition(tokens: [])
        let userResults = try await studentService.getStudents()
        
        self._tempData = []
        
        print("User results retrieved \(userResults.count)")
        for item in userResults {
            await self.appendTarget(r: MttTarget(student: item, service: self.studentService))
        }
        if(appResults != nil) {
            for item in appResults!.targets {
                await self.appendTarget(r: MttTarget(data: item))
            }
        }
        
        DispatchQueue.main.sync {
            self._intervalDurationType = userSettings.string(forKey: "intervalDurationType") ?? "sec"
            
            if(self._tempData.count == 0) {
                self._data = [];
                self.notifyListeners();
                self.loaded = true;
                return;
            }
        }
        print("results \(self._tempData.count)");
        if(reload != nil && reload!) {
            DispatchQueue.main.sync {
                self._data = []
            }
        }
        
        if(appResults != nil) {
            DispatchQueue.main.async {
                self._name = appResults!.name
            }
        }

        print("Creating object model");
        let resort = true;
        
        if(resort) {
            print("Sorting data");
            self.sortData();
        }
        
        print("Setting selected student");
        if(self._selectedId == nil && self._data.count > 0) {
            DispatchQueue.main.sync {
                self._selectedId = self._data[0].localId;
            }
        }
        if(reload != nil && reload!) {
            if(self._data.count > 0) {
                self.selected = self._data[0]
            } else {
                DispatchQueue.main.sync {
                    self._selectedId = nil
                }
            }
        }
        self._attempt = 0;
        
        self.notifyListeners();
        DispatchQueue.main.sync {
            self._data = self._tempData
            
            if(self.selected == nil && self._data.count > 0) {
                self.selected = self._data[0];
            }
            
            self.loaded = true;
        }
    }
    
    public func setMultiSelect(val: Bool) -> MttMultiTarget? {
        if(val) {
            self._multiSelect = MttMultiTarget(trackingTargets: self)
            self.selectedId = -1
        } else {
            self._multiSelect = nil;
            self.selectedId = self._data.first!.localId
        }
        return self._multiSelect
    }

    private func add(newItem: TrackedTarget) {
        let existingIndex = self._data.firstIndex(where: { val in
            newItem.name == val.name
        });
        if(existingIndex != nil) {
            print("data already exists");
            let existing = self._data[existingIndex!];
            existing.abc = newItem.abc;
            existing.behaviors = newItem.behaviors.map({ b in
                MttBehavior(behavior: b, token: newItem.token, studentName: newItem.name, abc: newItem.abc)
            });
            existing.groups = newItem.groups;
            print("Ignoring adding student already present \(newItem.name)");
            print("Groups \(existing.groups.count)");
            if(existing.groups.count == 0) {
                existing.groups = ["Default"];
            }

            self._groups.forEach { eg in
                if(existing.groups.firstIndex(where: { groupName in
                    groupName == eg.name
                }) == nil) {
                    eg.remove(val: existing);

                    if(eg.targets.count == 0) {
                        let index = self._groups.firstIndex { g in
                            g.name == eg.name
                        };
                        if(index != nil) {
                            self._groups.remove(at: index!)
                        }
                    }
                }
            }
            
            existing.groups.forEach { groupName in
                let groupIndex = self._groups.firstIndex(where: { val in
                    val.name == groupName
                });
                var group: TrackingGroup;
                if(groupIndex == nil) {
                    group = TrackingGroup(name: groupName);
                    print("Adding group \(groupName)");
                    self._groups.append(group);
                } else {
                    group = self._groups[groupIndex!];
                }
                
                let targetIndex = group.targets.firstIndex { obj in
                    obj.name == existing.name
                };
                if(targetIndex == nil) {
                    group.add(val: existing);
                }
            }
            self.notifyListeners();
            return;
        }
        
        self._data.append(MttTarget(data: newItem));
        
        self.sortData();

        print("Adding new target");
        if(self.selected == nil) {
            let first = self._data[0];
            self._selectedId = first.localId;
        }
        
        self.save();
        self._forceReload = true;
        self.notifyListeners();
    }

    private func sortData() {
        if(Thread.isMainThread) {
            self._data = self._data.sorted { obj1, obj2 in
                obj1.name < obj2.name
            };
            self._groups = self._groups.sorted(by: { obj1, obj2 in
                obj1.name < obj2.name
            });
        } else {
            DispatchQueue.main.sync {
                self._data = self._data.sorted { obj1, obj2 in
                    obj1.name < obj2.name
                };
                self._groups = self._groups.sorted(by: { obj1, obj2 in
                    obj1.name < obj2.name
                });
            }
        }
    }

    private func remove(item: MttTarget, fromApi: Bool) {
        print("Removing item \(item.token)");
        
        let removeIndex = self._data.firstIndex { val in
            val.localId == item.localId
        };
        if(removeIndex != nil) {
            self._data.remove(at: removeIndex!);
        }
        if(fromApi) {
            let api = ApiClient.Instance();
            api.remove(token: item.token);
        }
        item.groups.forEach { groupName in
            let groupIndex = self._groups.firstIndex(where: { obj in
                obj.name == groupName
            });
            
            if(groupIndex != nil) {
                self._groups.remove(at: groupIndex!);
            }
        }
        
        if(item.localId == self._selectedId && self._data.count > 0) {
            self._selectedId = self._data[0].localId;
        }
        self.save();
    }
    
    func addToken(tokenUrl: String) {
        let url = URLComponents(string: tokenUrl)!
        let token = url.queryItems!.first(where: { $0.name == "token" })?.value ?? ""
        
        if (token == "") {
            return
        }

        let response = ApiClient.Instance().getDefinition(tokens: [token]);
        response?.targets.forEach({ item in
            self.add(newItem: item);
        });
        self.sortData();
        self.save();
    }

    private func save() {
        let val: Array<String> = self._data.map({ t in
            t.token
        });
        UserDefaults.standard.setValue(val, forKey: "tracking-targets");
        print("Tokens saved \(val)");
    }
    
    public func cleanUpEvents() {
        let events: Array<SentMessage> = DataSendManager.instance.sentMessages
            .filter { message in
                let student = self.items.first { target in
                    if(message is ApiMessageQueueItem) {
                        target.token == (message as! ApiMessageQueueItem).token
                    } else {
                        target.token == (message as! QLMessageQueueItem).studentId
                    }
                };
                let behavior = student?.behaviors.first(where: { b in
                    b.id == message.behaviorId
                });
                
                return behavior != nil
            }
            .map { message in
            let student = self.items.first { target in
                if(message is ApiMessageQueueItem) {
                    target.token == (message as! ApiMessageQueueItem).token
                } else {
                    target.token == (message as! QLMessageQueueItem).studentId
                }
            };
            let behavior = student?.behaviors.first(where: { b in
                b.id == message.behaviorId
            });
            let retval = SentMessage(date: message.date, behavior: behavior?.title ?? "", item: message);
            
            return retval;
        }
        
        self._sentEvents = events.sorted(by: { $0.date > $1.date })
    }

    public func addNotification(_ message: String) {
        self._pushNotifications.append(message);
    }
    public func removeNotification(_ message: String) {
        let index = self._pushNotifications.firstIndex(of: message);
        if(index != nil) {
            self._pushNotifications.remove(at: index!)
        }
    }
    
    public func removeSentEvent(_ event: SentMessage) {
        let index = self._sentEvents.firstIndex(where: { s in
            s.date == event.date && s.behaviorName == event.behaviorName
        });
        if(index != nil && index! >= 0) {
            self._sentEvents.remove(at: index!)
            
            DataSendManager.instance.removeMessage(message: event.item)
        }
    }
}
