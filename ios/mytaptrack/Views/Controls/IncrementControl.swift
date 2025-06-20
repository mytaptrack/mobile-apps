//
//  IncrementControl.swift
//  mytaptrack
//
//  Created by System Admin on 6/15/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import SwiftUI

protocol IncrementObject {
    var value: String {
        get
        set
    }
    func increment() -> Void
    func decrement() -> Void
}

class IncrementObjectWrapper: IncrementObject, ObservableObject {
    private var _item: IncrementObject
    @Published var _value: String;
    var value: String {
        get { return self._item.value }
        set {
            self._item.value = newValue
            self._value = newValue
        }
    }
    var isMultiValue: Bool {
        get {
            return _item is IncrementObjectMulti && (_item as! any IncrementObjectMulti).isMultiValue
        }
    }
    var allValues: String {
        get {
            if(_item is IncrementObjectMulti) {
                return (_item as! IncrementObjectMulti).allValues
            }
            return _item.value
        }
    }
    
    init(_ item: IncrementObject) {
        _item = item
        _value = item.value
    }
    
    func increment() {
        _item.increment()
        _value = _item.value
    }
    func decrement() {
        _item.decrement()
        _value = _item.value
    }
}

struct IncrementControl: View {
    @ObservedObject var _obj: IncrementObjectWrapper
    
    var body: some View {
        HStack(spacing:10) {
            
            Image(systemName: "minus.circle")
                .padding(.leading, 15)
                .padding(.trailing, 15)
                .onTapGesture {
                    _obj.decrement()
                }
            
            if(_obj.isMultiValue) {
                Text(_obj.allValues)
                    .frame(width: 30)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
            } else {
                TextField("Value", text: $_obj.value)
                    .frame(width: 30)
                    .multilineTextAlignment(.center)
            }

            Image(systemName: "plus.circle")
                .padding(.leading, 15)
                .padding(.trailing, 15)
                .onTapGesture {
                    _obj.increment()
                }
            
        }
    }
    
    init(_ value: any IncrementObject) {
        _obj = IncrementObjectWrapper(value)
    }
}

struct IncrementControl_Previews: PreviewProvider {
    static var previews: some View {
        let item = MttServiceTracked("Item")
        IncrementControl(item)
    }
}
