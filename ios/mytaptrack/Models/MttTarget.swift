//
//  MttTarget.swift
//  IOS
//
//  Created by Nikody Keating on 12/10/22.
//

import Foundation

var localIdCounter: Int = 0;

class MttTarget: ObservableObject, Hashable {
    static func == (lhs: MttTarget, rhs: MttTarget) -> Bool {
        return lhs.localId == rhs.localId
    }
    
    @Published
    private var _name: String = ""
    @Published
    private var _behaviors: Array<IMttBehavior>;
    @Published
    private var _services: Array<IMttService>;
    @Published
    private var _behaviorUpdates: Int = 0
    @Published
    var _data: TrackedTarget
    private var _localId: Int;
    public var onRemove: (_ target: MttTarget) -> Void = { target in };
    
    @Published
    var userStudent = false
    
    @Published
    var schedules: [ActivityGroup] = []
    @Published
    var selectedSchedule: ActivityGroup?
    @Published
    var _selectedActivity: Activity?
    var selectedActivity: Activity? {
        get { return _selectedActivity }
        set {
            _selectedActivity = newValue
            print("Selected activity set to \(newValue?.title ?? "")")
        }
    }

    public init(student: QLStudentSummary, service: QLClient) {
        var behaviors = Array<IMttBehavior>()
        var index = 0
        for item in student.behaviors {
            behaviors.append(MttQLBehavior(behavior: item, student: student, order: index))
            index += 1
        }
        
        let services = Array<MttService>()
//        if(data.services != nil) {
//            data.services!.forEach { service in
//                services.append(MttService(service: service, token: data.token))
//            }
//        }
        self._behaviors = behaviors
        self._services = services
        
        var abcCollection: AbcCollection? = nil
        if(student.abc != nil) {
            abcCollection = AbcCollection(name: student.abc!.name, tags: [], antecedents: student.abc!.antecedents, consequences: student.abc!.consequences)
        }
        let nickname = student.details!.nickname ?? "\(String(describing: student.details?.firstName)) \(String(describing: student.details?.lastName))"
        self._data = TrackedTarget(token: student.studentId!, name: nickname, groups: [], abc: abcCollection, behaviors: [])
        self._localId = localIdCounter;
        localIdCounter += 1
        self.userStudent = true
        self.name = self._data.name

    }
    
    public init(data: TrackedTarget, schedules: [ActivityGroup] = []) {
        var behaviors = Array<MttBehavior>()
        data.behaviors.forEach { behavior in
            behaviors.append(MttBehavior(behavior: behavior, token: data.token, studentName: data.name, abc: data.abc))
        }
        self._behaviors = behaviors.sorted(by: { a, b in
            a.order < b.order
        })
        var services = Array<MttService>()
        if(data.services != nil) {
            data.services!.forEach { service in
                services.append(MttService(service: service, token: data.token))
            }
        }
        
        self._services = services
        self._data = data
        self._localId = localIdCounter;
        localIdCounter += 1
        self.userStudent = data.userStudent ?? false
        self.schedules = schedules
    }

    public var behaviors: Array<IMttBehavior> {
        get {
            return self._behaviors;
        }
        set {
            print("Processing behaviors")
            self._behaviors.forEach({ behavior in
                let ni = self._behaviors.firstIndex { obj in
                    return obj.title == behavior.title;
                };
                if(ni != nil) {
                    print("Setting behavior \(behavior.title)");
                    behavior.setDurationAndAbc(duration: self._behaviors[ni!].durationOn, intensity: self._behaviors[ni!].intensity, abc: self._behaviors[ni!].abc);
                }
            });

            print("Getting non-existent behaviors")
            newValue.forEach { behavior in
                if(self._behaviors.firstIndex(where: { obj in
                    obj.title == behavior.title
                }) == nil) {
                    self._behaviors.append(behavior);
                }
            }
            
            print("Removing old behaviors")
            self._behaviors.removeAll(where: { behavior in
                if(_behaviors.firstIndex(where: { obj in
                    obj.title == behavior.title
                }) == nil) {
                    return true
                }
                return false
            });
            
            self._behaviors = self._behaviors.sorted { (obj1: IMttBehavior, obj2: IMttBehavior) in
                obj1.order < obj2.order
            };
            _behaviorUpdates += 1
        }
    }
    public var services: Array<IMttService> {
        get {
            return self._services
        }
        set {
            
        }
    }
    public var name: String {
        get { return self._data.name; }
        set { self._data.name = newValue }
    }
    public var token: String {
        get { return self._data.token; }
        set { }
    }
    public var abc: AbcCollection? {
        get { return self._data.abc; }
        set { self._data.abc = newValue; }
    }
    public var localId: Int {
        get { return self._localId; }
        set { }
    }
    public var groups: Array<String> {
        get { return self._data.groups; }
        set { self._data.groups = newValue; }
    }

    public func sendNotes(notes: QLStudentNote) -> IMessageQueueItem {
        print("Sending notes to selected student \(self.localId)");
        if(self.userStudent) {
            return DataSendManager.instance.sendNotesWithQL(studentId: self.token, product: "behavior", notes: notes.note)
        } else {
            return DataSendManager.instance.sendNotesWithApi(token: self.token, product: "behavior", notes: notes.note);
        }
    }
    
    public func delete() {
        print("Deleting student from app \(self.token)")
        ApiClient.Instance().remove(token: self.token)
        
        self.onRemove(self);
    }
    
    public func hash(into hasher: inout Hasher) {
        return hasher.combine(self.localId)
    }
}
