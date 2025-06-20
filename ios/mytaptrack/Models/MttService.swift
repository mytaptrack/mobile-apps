//
//  MttService.swift
//  mytaptrack
//
//  Created by System Admin on 6/14/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation
import SwiftUI

class MttServiceModification: ObservableObject {
    var name: String
    @Published
    private var _used: Bool
    var used: Bool {
        get { return _used }
        set { _used = newValue }
    }
    
    public init(_ name: String, _ used: Bool) {
        self.name = name
        _used = used
    }
    
}

class MttServiceTracked: IncrementObject {
    var formatter = NumberFormatter()

    private var _name: String = ""
    var name: String {
        get { return _name }
        set { _name = newValue }
    }
    @Published
    private var _count: Int
    var count: Int {
        get { return _count }
        set { _count = newValue }
    }
    var value: String {
        get { return "\(count)" }
        set { count = Int(truncating: formatter.number(from: newValue) ?? 0) }
    }
    
    public init(_ name: String) {
        _name = name
        _count = 0
    }
    
    func getValueBinding() -> Binding<Int> {
        return Binding(get: { return self._count; }, set: { newValue in self._count = newValue })
    }
    
    func increment() {
        count += 1
    }
    func decrement() {
        count -= 1
    }
}

class IMttService: ObservableObject {
    private var _order: Int
    private var _title: String
    var order: Int {
        get { return _order }
    }
    var title: String {
        get { return _title }
    }
    
    var durationOn: Bool {
        get { return false }
        set { }
    }
    var trackedItems: Array<MttServiceTracked> {
        get { return Array() }
    }
    var modifications: Array<MttServiceModification> {
        get { return Array() }
    }
    var percent: Int {
        get { return 0 }
        set { }
    }
    
    init(_ title: String, _ order: Int) {
        _title = title
        _order = order
    }
}

class MttService: IMttService {
    private var _startTime: String?
    private var _endTime: String?
    private var _service: TrackedService
    private var _token: String
    @Published
    private var _durationOn: Bool = false
    override var durationOn: Bool {
        get { return _durationOn }
        set {
            _durationOn = newValue
            if(!newValue) {
                _modifications.forEach { item in
                    item.used = false
                }
                _trackedItems.forEach { item in
                    item.count = 0
                }
                self._startTime = nil
                self._endTime = nil
                self.track();
            } else {
                self._endTime = DataSendManager.instance.getTimeStamp()
                self.track()
            }
        }
    }
    
    private var _modifications: Array<MttServiceModification>
    private var _trackedItems: Array<MttServiceTracked>
    private var _percent: Int = 0
    override var percent: Int {
        get { return _percent }
        set { _percent = newValue }
    }
    
    public init(service: TrackedService, token: String) {
        _service = service
        _token = token
        _durationOn = false
        var trackedItems: Array<MttServiceTracked> = Array()
        service.trackedItems?.forEach { item in
            trackedItems.append(MttServiceTracked(item))
        }
        self._trackedItems = trackedItems
        
        var modifications: Array<MttServiceModification> = Array()
        service.modifications?.forEach { item in
            modifications.append(MttServiceModification(item, false))
        }
        self._modifications = modifications
        super.init(service.title, service.order!)
    }
    
    override var trackedItems: Array<MttServiceTracked> {
        get { return self._trackedItems }
    }
    override var modifications: Array<MttServiceModification> {
        get { return self._modifications }
    }
    
    private func track() {
        var modifications = Array<String>();
        self._modifications.forEach { mod in
            if(mod.used) {
                modifications.append(mod.name);
            }
        }
        var progress = Array<ProgressItem>();
        self.trackedItems.forEach { item in
            progress.append(ProgressItem( name: item.name, value: item.count))
        }
        self._startTime = DataSendManager.instance.trackServiceWithApi(token: self._token, serviceId: self._service.id, modifications: modifications, progress: progress, startDate: self._startTime, endTime: self._endTime, metadata: nil)

    }
}
