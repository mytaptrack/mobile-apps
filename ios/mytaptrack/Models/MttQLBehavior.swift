//
//  MttQLBehavior.swift
//  mytaptrack
//
//  Created by Nikody Keating on 8/8/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

class MttQLBehavior: IMttBehavior {
    private var _behavior: QLTrackable;
    @Published
    private var _inflight: QLMessageQueueItem? = nil
//    private var _durationOn: Bool = false
    private var _abc: AbcCollection? = nil
    private var _student: QLStudentSummary
    private var _order: Int
    private var _maxIntensity: Int?

    public init(behavior: QLTrackable, student: QLStudentSummary, order: Int, abc: QLAbcCollection? = nil) {
        self._behavior = behavior
        self._student = student
        if(student.abc != nil && behavior.trackAbc == true) {
            self._abc = AbcCollection(name: student.abc!.name, antecedents: student.abc!.antecedents, consequences: student.abc!.consequences)
        }
        self._order = student.behaviors.firstIndex(where: { item in
            return item.id == behavior.id
        }) ?? 0
        _maxIntensity = behavior.intensity
        super.init(behavior.id)
    }
    public override var isAbc: Bool {
        get {
            return self._behavior.trackAbc == true && self._abc != nil
        }
    }
    public override var durationOn: Bool {
        get {
            if(self._inflight == nil) {
                return false
            }
            return self._inflight!.notStopped!;
        }
    }
    public override var order: Int {
        get { return self._order; }
    }
    public override var title: String {
        get { return self._behavior.name; }
        set { self._behavior.name = newValue }
    }
    public override var isDuration: Bool {
        get { return self._behavior.isDuration ?? false; }
    }
    public override var abc: AbcCollection? {
        get { return self._abc; }
    }
    public override var antecedent: String {
        get {
            if(self._inflight == nil) {
                return ""
            }
            return self._inflight!.antecedent ?? ""
        }
        set {
            if(self._inflight == nil) {
                print("Antecedent inflight not set")
                return
            }
            if(self._inflight!.antecedent == newValue) {
                print("No antecedent change")
                return
            }
            print("Setting antecedent");
            self._inflight!.antecedent = newValue;
            self.trackEvent()
        }
    }
    public override var consequence: String {
        get {
            if(self._inflight == nil) {
                return "";
            }
            return self._inflight!.consequence ?? ""
        }
        set {
            if(self._inflight == nil) {
                print("Consequence inflight not set")
                return;
            }
            print("Setting consequence")
            self._inflight!.consequence = newValue
        }
    }
    public override var intensity: Int {
        get {
            if(self._inflight == nil) {
                return 0;
            }
            return self._inflight!.intensity ?? 0
        }
        set {
            if(self._inflight == nil) {
                print("Intensity inflight not set")
                return;
            }
            print("Setting intensity")
            self._inflight!.intensity = newValue
        }
    }
    public override var maxIntensity: Int {
        get { return _maxIntensity ?? 0 }
    }
    public override var isIntensity: Bool {
        get {
            if(maxIntensity > 0) {
                return true
            }
            return false
        }
    }

    public override func trackEvent() {
        print("Calling track api");
        DataSendManager.instance.trackWithQL(data: self._inflight!)
    }
    
    public override func click() async -> Bool {
        print("click() \(self.title)")

        let nowEpoc = Int64(Date.now.timeIntervalSince1970 * 1000)

        print("Checking abc \(String(describing: self._behavior.trackAbc)), and abc data \(self._abc != nil)");
        if(self._behavior.isDuration == true) {
            if(self._inflight == nil || self._inflight!.notStopped == false) {
                self._inflight = QLMessageQueueItem(
                    date: DataSendManager.instance.getTimeStamp(),
                    dateEpoc: nowEpoc,
                    metadata: TrackMetadata(studentName: self._student.details?.nickname ?? "", behaviorName: self._behavior.name),
                    studentId: self._student.studentId!,
                    deviceId: DataSendManager.instance.deviceId,
                    timezone: TimeZone.current.identifier,
                    behaviorId: self._behavior.id,
                    antecedent: "",
                    consequence: "",
                    intensity: nil,
                    note: nil,
                    remove: false,
                    notStopped: true
                );
            } else {
                self._inflight!.duration = Int(nowEpoc - self._inflight!.dateEpoc!)
                self._inflight!.notStopped = false;
            }
        } else {
            self._inflight = QLMessageQueueItem(
                date: DataSendManager.instance.getTimeStamp(),
                dateEpoc: nowEpoc,
                metadata: TrackMetadata(studentName: self._student.details?.nickname ?? "", behaviorName: self._behavior.name),
                studentId: self._student.studentId!,
                deviceId: DataSendManager.instance.deviceId,
                timezone: TimeZone.current.identifier,
                behaviorId: self._behavior.id,
                antecedent: "",
                consequence: "",
                note: nil,
                remove: false,
                notStopped: false
            )
        }
        self.trackEvent()
        
        return self._abc != nil || isIntensity
    }

    public override func setDurationAndAbc(duration: Bool, intensity: Int?, abc: AbcCollection?) {
//        self._durationOn = duration;
        self._abc = abc;
        self._maxIntensity = intensity;
    }
}
