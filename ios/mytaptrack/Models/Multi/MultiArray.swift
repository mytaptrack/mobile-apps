//
//  MultiArray.swift
//  mytaptrack
//
//  Created by System Admin on 6/16/23.
//  Copyright © 2023 mytaptrack. All rights reserved.
//

import Foundation

class MultiArray<T, U> {
    var primary: Array<T>
    var compatible: Array<U>

    init(primary: Array<T> = Array()) {
        self.primary = primary
        self.compatible = Array()
    }

    // Implementing array functions for primary
    func append(_ newElement: T) {
        primary.append(newElement)
        compatible.append(newElement as! U)
    }

    func removeAll() {
        primary.removeAll()
        compatible.removeAll()
    }
    func removeAll(_ whereFunction: (_ item: T) -> Bool) {
        primary.removeAll(where: { item in
            return whereFunction(item)
        })
        compatible.removeAll(where: { item in
            return whereFunction(item as! T)
        })
    }
    func remove(at index: Int) -> T {
        let retval = primary.remove(at: index)
        compatible.remove(at: index)
        return retval
    }

    var count: Int {
        return primary.count
    }
    
    var first: T? {
        return primary.first
    }
    
    func first(_ whereFunc: (_ item: T) -> Bool) -> T? {
        return primary.first(where: { item in
            return whereFunc(item)
        })
    }
    
    func forEach(_ body: @escaping (_ item: T) -> Void) {
        primary.forEach({ item in
            body(item)
        })
    }

    subscript(index: Int) -> T {
        get {
            return primary[index]
        }
        set {
            primary[index] = newValue
        }
    }
}
