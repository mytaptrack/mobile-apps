//
//  MultiBehavior.swift
//  mytaptrack
//
//  Created by System Admin on 6/16/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation

class MttMultiTargetBehavior: IMttBehavior {
    private var _behaviors: Array<IMttBehavior>
    private var _id: String
    private var _consequence: String = ""
    
    override var isAbc: Bool {
        get { return _behaviors.first!.isAbc }
    }
    override var durationOn: Bool {
        get { return _behaviors.first!.durationOn }
    }
    override var order: Int {
        get { return _behaviors.first!.order }
    }
    override var title: String {
        get { return _behaviors.first!.title }
        set { }
    }
    override var isDuration: Bool {
        get { return _behaviors.first!.isDuration; }
    }
    override var abc: AbcCollection? {
        get { return _behaviors.first!.abc }
    }
    override var antecedent: String {
        get {
            return _behaviors.first!.antecedent
        }
        set {
            for i in 0...(_behaviors.count - 1) {
                _behaviors[i].antecedent = newValue
            }
        }
    }
    override var consequence: String {
        get {
            return _behaviors.first!.consequence
        }
        set {
            for i in 0...(_behaviors.count - 1) {
                _behaviors[i].consequence = newValue
            }
        }
    }
    
    init(_ item: IMttBehavior) {
        _behaviors = Array()
        _behaviors.append(item)
        _id = item.id
        
        super.init(item.id)
    }
    
    func isBehavior(_ behavior: IMttBehavior) -> Bool {
        if(behavior.title == title && behavior.isDuration == isDuration) {
            _behaviors.append(behavior)
            return true
        }
        return false
    }
    
    override func trackEvent() {
        for item in _behaviors {
            item.trackEvent()
        }
    }
    
    override func click() async -> Bool {
        var retval: Bool = false;
        for item in _behaviors {
            retval = await item.click() || retval
        }
        return retval;
    }
    override func setDurationAndAbc(duration: Bool, intensity: Int?, abc: AbcCollection?) {
        _behaviors.forEach { item in
            item.setDurationAndAbc(duration: duration, intensity: intensity, abc: abc)
        }
    }
}
