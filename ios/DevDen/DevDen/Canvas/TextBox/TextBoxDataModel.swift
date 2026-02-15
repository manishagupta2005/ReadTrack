//
//  TextBoxDataModel.swift
//  DevDen
//
//  Created by Kartik Kaushik on 13/02/26.
//

import Foundation
import SwiftUI

struct CanvasTextBox: Identifiable {
    let id =  UUID()
    var attributedText: AttributedString
    var position: CGPoint
    var size: CGSize
    var alignment: TextAlignment
}
