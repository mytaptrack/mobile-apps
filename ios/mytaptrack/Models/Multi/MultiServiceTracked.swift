//
//  MultiServiceTracked.swift
//  mytaptrack
//
//  Created by System Admin on 6/16/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation

protocol IncrementObjectMulti: IncrementObject {
    var isMultiValue: Bool {
        get
    }
    var allValues: String {
        get
    }
}

class MttServiceMultiTracked : MttServiceTracked, IncrementObjectMulti {
    @Published
    var _isMultiValue: Bool;
    var isMultiValue: Bool {
        get { return _isMultiValue }
    }
    @Published
    private var _allValues: String
    private var _uniqueValues: Array<Int> = Array()
    var allValues: String {
        get { return _allValues }
    }
    
    var _trackedItems: Array<MttServiceTracked>
    var _gcount: Int
    
    override var count: Int {
        get { return _gcount }
        set {
            _gcount = newValue
            _allValues = "\(newValue)"
            _trackedItems.forEach { item in
                item.count = newValue
            }
        }
    }
    
    init(_ tracked: MttServiceTracked) {
        _trackedItems = Array()
        _trackedItems.append(tracked)
        _gcount = tracked.count
        _isMultiValue = false
        _allValues = "\(tracked.count)"
        _uniqueValues.append(tracked.count)
        super.init(tracked.name)
    }

    override func increment() {
        _gcount += 1
        _trackedItems.forEach { item in
            item.increment()
        }
        rebuildAll()
    }
    override func decrement() {
        _gcount -= 1
        _trackedItems.forEach { item in
            item.decrement()
        }
        rebuildAll()
    }
    
    private func rebuildAll() {
        _allValues = ""
        _uniqueValues.removeAll()
        _trackedItems.forEach { item in
            if(_uniqueValues.count == 0) {
                _allValues = "\(item.count)"
                _uniqueValues.append(item.count)
            } else {
                if(!_uniqueValues.contains(item.count)) {
                    _allValues += ", \(item.count)"
                    _uniqueValues.append(item.count)
                }
            }
        }
    }
    
    func isSame(_ tracked: MttServiceTracked) -> Bool {
        if(tracked.name == name) {
            if(_trackedItems.first(where: {item in item === tracked }) == nil) {
                if(_trackedItems.first!.count != tracked.count) {
                    _isMultiValue = true;
                    if(!_uniqueValues.contains(tracked.count)) {
                        _uniqueValues.append(tracked.count)
                        _allValues += ", \(tracked.count)"
                    }
                }
                _trackedItems.append(tracked)
            }
            return true
        }
        return false
    }
}
