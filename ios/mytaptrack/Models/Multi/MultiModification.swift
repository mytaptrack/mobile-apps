//
//  MultiModification.swift
//  mytaptrack
//
//  Created by System Admin on 6/16/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation

class MttServiceMultiModification: MttServiceModification {
    private var _modifications: Array<MttServiceModification>
    @Published
    private var _used: Bool
    
    override var used: Bool {
        get { return _used }
        set {
            _used = newValue
            _modifications.forEach { item in
                item.used = newValue
            }
        }
    }
    
    init(_ mod: MttServiceModification) {
        _modifications = Array()
        _modifications.append(mod)
        _used = mod.used
        super.init(mod.name, mod.used)
    }
    
    func isSame(_ mod: MttServiceModification) -> Bool {
        if(mod.name == name) {
            if(_modifications.first(where: { item in return item === mod}) == nil) {
                _modifications.append(mod)
            }
            return true
        }
        return false
    }
}
