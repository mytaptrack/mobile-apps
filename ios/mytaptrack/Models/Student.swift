//
//  Student.swift
//  mytaptrack
//
//  Created by Nikody Keating on 5/15/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation

class Student: ObservableObject {
    @Published var id: String? = nil
    @Published var firstName: String = ""
    @Published var lastName: String = ""
    @Published var nickname: String = ""
    @Published var schoolId: String = ""
    
    @Published var behaviors: [MttBehavior] = []
}
