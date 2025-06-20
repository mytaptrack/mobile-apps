//
//  EncryptString.swift
//  mytaptrack
//
//  Created by Nikody Keating on 9/2/24.
//  Copyright © 2024 mytaptrack. All rights reserved.
//

import Foundation
import RNCryptor

let encryptionKey = "O2ucjkiuMTQar5QbmngZ1zueHb1cmGCiUqdobEauzMUeaAhvKF0dMnRUFr8JhoLDyE2cmCYXvqZmleGM1xrk3LoW2S7Vruue9UR6NBKJoGWhU6VgcB9E7B7APDPwRaBSauA5Od1pWYSuPywDfOWOlOpIweNh0655ckLC2pSASO7d7oSpRxF0Sog6cK3Qe975OXKwie4m";

let encDecoder = JSONDecoder()
let encEncoder = JSONEncoder()

extension String {
    func encrypt() -> String? {
        let rawData = self.data(using: .utf8)
        if(rawData == nil) {
            return nil
        }

        let cypherData = RNCryptor.encrypt(data: rawData!, withPassword: encryptionKey)
        
        return cypherData.base64EncodedString()
    }
    
    func decrypt() -> String? {
        let encryptedData = Data.init(base64Encoded: self)!
        let decryptedData = try? RNCryptor.decrypt(data: encryptedData, withPassword: encryptionKey)
        if(decryptedData == nil) {
            return nil
        }
        let decryptedString = String(data: decryptedData!, encoding: .utf8)!
        
        let base64Decode = try? decryptedString.base64DecodedString()
        
        return base64Decode
    }
    
    func decode<T: Decodable>() -> T? {
        let data = self.data(using: .utf8)
        
        if(data == nil) {
            return nil
        }
        
        return try? encDecoder.decode<T>(T.self, from: data!)
    }
    
    static func encode<T: Encodable>(_ value: T) -> String? {
        let data = try? encEncoder.encode(value)
        if(data == nil) {
            return nil
        }
        
        return data?.base64EncodedString()
    }
}

