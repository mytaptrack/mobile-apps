//
//  MttBehavior.swift
//  IOS
//
//  Created by Nikody Keating on 12/10/22.
//

import Foundation

class IMttBehavior : Identifiable {
    private var _id: String
    
    var isAbc: Bool {
        get { return false }
    }
    var isIntensity: Bool {
        get { return false }
    }
    var durationOn: Bool {
        get { return false }
    }
    var order: Int {
        get { return 0 }
    }
    var title: String {
        get { return "" }
        set { }
    }
    var isDuration: Bool {
        get { return false }
    }
    var abc: AbcCollection? {
        get { return nil }
    }
    var antecedent: String {
        get { return "" }
        set { }
    }
    var antecedents: [String] {
        get { return [] }
    }
    var consequence: String {
        get { return "" }
        set { }
    }
    var consequences: [String] {
        get { return [] }
    }
    var id: String {
        get { return _id }
    }
    
    var intensity: Int {
        get { return 0 }
        set { }
    }
    var maxIntensity: Int {
        get { return 0 }
    }
    
    init(_ id: String) {
        _id = id
    }

    func trackEvent() {}
    
    func click() async -> Bool { return false }

    func setDurationAndAbc(duration: Bool, intensity: Int?, abc: AbcCollection?) {}
}

class MttBehavior: IMttBehavior {
    private var _behavior: TrackedBehavior;
    private var _inflight: TrackedInFlightData? = nil;
    private var _token: String
    private var _studentName: String
    private var _antecedent: String = ""
    private var _consequence: String = ""
    private var _durationOn: Bool = false
    private var _abc: AbcCollection? = nil
    private var _maxIntensity: Int? = nil

    public init(behavior: TrackedBehavior, token: String, studentName: String, abc: AbcCollection?) {
        self._behavior = behavior;
        self._token = token;
        self._studentName = studentName;
        if(behavior.abc ?? false && abc!.antecedents.count > 0 && abc!.consequences.count > 0) {
            self._abc = abc;
        }
        self._maxIntensity = behavior.intensity;
        self._durationOn = behavior.durationOn ?? false;
        super.init(behavior.id);
    }

    public override var isAbc: Bool {
        get { return self._behavior.abc ?? false && self._abc != nil }
    }
    public override var durationOn: Bool {
        get { return self._durationOn; }
    }
    public override var order: Int {
        get { return self._behavior.order; }
    }
    public override var title: String {
        get { return self._behavior.title; }
        set { self._behavior.title = newValue }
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
                return "";
            }
            return self._antecedent;
        }
        set {
            if(self._inflight == nil) {
                print("Antecedent inflight not set");
                return;
            }
            print("Setting antecedent");
            self._antecedent = newValue;
        }
    }
    public override var antecedents: [String] {
        get { return self._abc?.antecedents ?? [] }
    }
    public override var consequence: String {
        get {
            if(self._inflight == nil) {
                return ""
            }
            return self._consequence
        }
        set {
            if(self._inflight == nil) {
                print("Consequence inflight not set")
                return;
            }
            print("Setting consequence")
            self._consequence = newValue
        }
    }
    override var consequences: [String] {
        get { return self._abc?.consequences ?? [] }
    }
    
    public override var intensity: Int {
        get {
            if(self._inflight == nil) {
                return 0
            }
            if(self._inflight!.intensity == nil) {
                return 1
            }
            return self._inflight!.intensity!
        }
        set {
            if(self._inflight == nil) {
                print("Intensity inflight not set")
                return;
            }
            self._inflight?.intensity = newValue
        }
    }
    public override var maxIntensity: Int {
        get { return self._maxIntensity ?? 0 }
    }
    public override var isIntensity: Bool {
        get { return self.maxIntensity > 0 }
    }

    public override func trackEvent() {
        print("Tracking event");
        let api = DataSendManager.instance;
        var abc: TrackedInFlightData? = nil;
        if(self._antecedent != "") {
            abc = TrackedInFlightData(
                date: utcDateFormatter.string(from: .now),
                antecedent: self._antecedent,
                consequence: self._consequence
            );
        }
        
        print("Calling api");
        api.trackWithApi(token: self._token, behaviorId: self._behavior.id, abcData: abc, intensity: intensity, metadata: TrackMetadata(
                studentName: self._studentName,
                behaviorName: self.title
        ));
        if(self._inflight != nil) {
            self._inflight = nil;
            self._antecedent = "";
            self._consequence = "";
        }
    }
    
    public override func click() async -> Bool {
        print("click() \(self.title)");
        if(self.isDuration) {
            print("Setting duration on/off \(self._durationOn)");
            self._durationOn = !self._durationOn;
            print("Complete duration on/off \(self._durationOn)");
        }

        print("Checking abc \(String(describing: self._behavior.abc)), and abc data \(self._abc != nil)");
        if((self._behavior.abc ?? false || self.maxIntensity > 0 ) && self._inflight == nil && (self._abc != nil || self.maxIntensity > 0) && (!self.isDuration || self._durationOn)) {
            print("Setting in flight data \(self.isDuration) \(self._durationOn)");
            self._inflight = TrackedInFlightData( date: utcDateFormatter.string(from: .now), antecedent: "", consequence: "", intensity: nil );
            return true;
        } else {
            print("Tracking event");
            self.trackEvent();
            return false;
        }
    }

    public override func setDurationAndAbc(duration: Bool, intensity: Int?, abc: AbcCollection?) {
        self._durationOn = duration;
        self._abc = abc;
        self._maxIntensity = intensity
    }
}
