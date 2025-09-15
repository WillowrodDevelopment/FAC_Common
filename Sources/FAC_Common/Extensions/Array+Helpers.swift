//
//  Array+Helpers.swift
//  FakeAChip
//
//  Created by Mike Hall on 18/01/2022.
//

import Foundation

public extension Array {
    
    public subscript(_ ix: UInt8) -> Element {
        return self[Int(ix)]
    }
    
    public subscript(_ ix: UInt16) -> Element {
        return self[Int(ix)]
    }
    
    public func copy() -> [Element] {
        return Array(self)
    }
}

public extension ContiguousArray {

    public subscript(_ ix: UInt8) -> Element {
        return self[Int(ix)]
    }

    public subscript(_ ix: UInt16) -> Element {
        return self[Int(ix)]
    }
}

public extension Array<Any>.SubSequence {
    
    public subscript(_ ix: UInt8) -> Element {
        return self[Int(ix)]
    }
    
    public subscript(_ ix: UInt16) -> Element {
        return self[Int(ix)]
    }
    
    public func copy() -> [Element] {
        return Array(self)
    }
}


//extension Array<UInt8> {
//    func write() -> String {
//        var returnString: String = ""
//        self.forEach{ byte in
//            returnString += "\(byte.hex()) "
//        }
//        if !returnString.isEmpty {
//            returnString.removeLast()
//        }
//        return returnString
//    }
//
////    func toZXImageData() -> String? {
////        var screenImage = ZXBitmap(width: 256, height: 192, color: ZXColor.red)
////        screenImage.setAttributes(bytes: self[6144...6911], flashing: false)
////        screenImage.blat(bytes: self[0...6143])
////        let image = UIImage(bitmap: screenImage)
////        return image?.pngData()?.base64EncodedString()
////    }
//
////    func toScreenShot() -> String {
////            if self.count > 6911 {
////                if let string = Array(self[0...6911]).toZXImageData(){
////                    return string
////                }
////            }
////        return ""
////    }
//
////    func toZXCharacterString(offset: Int) -> String {
////        var string = ""
////        self.forEach{byte in
////            let myASCIICharacter = Int(byte) - offset
////       //     if byte >= 0x20 + offset, byte <= 0x7F + offset{
////                string = "\(string)\(myASCIICharacter.toZXCharacter())"  //\(String(UnicodeScalar(UInt8(byte - offset + 0x20))))"
//////            } else {
//////                string = "\(string)~"
//////            }
////        }
////        return string
////    }
//}
