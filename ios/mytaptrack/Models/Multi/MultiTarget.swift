//
//  MultiTarget.swift
//  mytaptrack
//
//  Created by System Admin on 6/16/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation

class MttMultiTarget: MttTarget {
    private var trackingTargets: TrackingTargets;
    public var selectableItems: Array<MttMultiTargetSelectionItem>
    @Published
    private var _behaviors: MultiArray<MttMultiTargetBehavior, IMttBehavior> = MultiArray()
    override public var behaviors: Array<IMttBehavior> {
        get { return _behaviors.compatible }
        set { }
    }
    @Published var _services: MultiArray<MttMultiTargetService, IMttService>
    override public var services: Array<IMttService> {
        get { return _services.compatible }
        set { }
    }
    @Published
    private var selectedItems: Array<MttMultiTargetSelectionItem>
    public init(trackingTargets: TrackingTargets) {
        self.trackingTargets = trackingTargets
        selectableItems = Array()
        selectedItems = Array()
        _services = MultiArray()
        super.init(data: TrackedTarget(token: "", name: "", groups: Array<String>(), behaviors: Array<TrackedBehavior>()))
    }
    
    public func loadTargets() {
        var index = 0
        self.selectedItems.removeAll()
        self.selectableItems.removeAll()
        for item in trackingTargets.items {
            let selection = MttMultiTargetSelectionItem(id: index, target: item, onSelectionChange: onSelectionChange)
            self.selectableItems.append(selection)
            index += 1
        }
    }
    
    public func onSelectionChange(item: MttMultiTargetSelectionItem) {
        print("Selection Changed")
        if(!item.selected) {
            print("Removing all items")
            self.selectedItems.removeAll(where: { val in item.localId == val.localId })
        } else {
            print("Adding item")
            self.selectedItems.append(item)
        }
        self.loadEvents()
    }
    
    public func loadEvents() {
        print("Processing behaviors")
        if(self.selectedItems.count == 0) {
            print("Removing all behaviors")
            self._behaviors.removeAll()
            self._services.removeAll()
        } else {
            print("Filtering behaviors")
            self._behaviors.removeAll()
            self.selectedItems.first!.target.behaviors.forEach { item in
                let newItem = MttMultiTargetBehavior(item as! MttBehavior)
                self._behaviors.append(newItem)
            }
            if(_behaviors.count > 1) {
                for target in self.selectedItems {
                    self._behaviors.removeAll({ item in return target.target.behaviors.firstIndex(where: { b in item.isBehavior(b) }) == nil })
                }
            }
            
            // Services
            _services.removeAll()
            
            selectedItems.first!.target.services.forEach { item in
                _services.append(MttMultiTargetService(item))
            }
            if(_services.count > 1) {
                for target in self.selectedItems {
                    self._services.removeAll({ item in return target.target.services.firstIndex(where: { b in item.isSame(b) }) == nil
                    })
                }
            }
        }
        
        print("Processing Complete")
    }

    class MttMultiTargetSelectionItem: ObservableObject {
        public var localId: Int
        private var _onSelectionChange: (_ item: MttMultiTargetSelectionItem) -> Void;
        public var target: MttTarget
        public var name: String {
            get {
                return target.name
            }
        }
        @Published
        private var _selected: Bool
        public var selected: Bool {
            get {
                return self._selected
            }
            set {
                if(self._selected != newValue) {
                    self._selected = newValue
                    _onSelectionChange(self)
                }
            }
        }
        
        public init(id: Int, target: MttTarget, onSelectionChange: @escaping (_ item: MttMultiTargetSelectionItem) -> Void) {
            self.target = target
            self._selected = false
            self._onSelectionChange = onSelectionChange;
            self.localId = id
        }
        
        public func toggle() {
            self._selected = !self._selected
            print("Selection state ", self._selected);
            self._onSelectionChange(self)
        }
    }

}
