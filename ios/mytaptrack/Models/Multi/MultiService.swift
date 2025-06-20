//
//  MultiService.swift
//  mytaptrack
//
//  Created by System Admin on 6/16/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation

class MttMultiTargetService: IMttService {
    private var _services: Array<IMttService>
    private var _trackedItems: MultiArray<MttServiceMultiTracked, MttServiceTracked>
    private var _modifications: MultiArray<MttServiceMultiModification, MttServiceModification>
    @Published
    private var _durationOn: Bool

    override var trackedItems: Array<MttServiceTracked> {
        get { return _trackedItems.compatible }
    }
    public override var modifications: Array<MttServiceModification> {
        get { return _modifications.compatible }
    }
    override var durationOn: Bool {
        get { return _durationOn }
        set {
            _durationOn = newValue
            _services.forEach { item in
                item.durationOn = newValue
            }
        }
    }
    
    override var percent: Int {
        get { return _services.first!.percent }
        set {
            _services.forEach { item in
                item.percent = newValue
            }
        }
    }
    
    init(_ target: IMttService) {
        let ti: MultiArray<MttServiceMultiTracked, MttServiceTracked> = MultiArray()
        target.trackedItems.forEach { item in
            ti.append(MttServiceMultiTracked(item))
        }
        
        let mods: MultiArray<MttServiceMultiModification, MttServiceModification> = MultiArray()
        target.modifications.forEach { item in
            mods.append(MttServiceMultiModification(item))
        }
        
        _durationOn = target.durationOn
        _services = Array()
        _services.append(target)
        _trackedItems = ti
        _modifications = mods
        
        super.init(target.title, target.order)
    }
    
    func isSame(_ val: IMttService) -> Bool {
        if(val.title == title) {
            _services.append(val)
            
            val.modifications.forEach { item in
                if(_modifications.first({ mod in return mod.isSame(item)}) == nil) {
                    _modifications.append(MttServiceMultiModification(item))
                }
            }
            val.trackedItems.forEach { item in
                if(_trackedItems.first({ t in return t.isSame(item)}) == nil) {
                    _trackedItems.append(MttServiceMultiTracked(item))
                }
            }
            return true
        }
        return false
    }
}
