//
//  StihFont.swift
//  Stih
//
//  Created by Igor Katselenbogen on 22/02/25.
//

import SwiftUI

extension Font {
  enum Oswald: String, CaseIterable {
    case regular = "Oswald-Regular"
    case medium = "Oswald-Regular_Medium"
    case semiBold = "Oswald-Regular_SemiBold"
  }

  enum Literata: String, CaseIterable {
    case regular = "Literata-Regular"
    case semiBold = "Literata-Regular_SemiBold"
    case italic = "Literata-Italic"
  }

  static func oswald(_ face: Oswald, size: CGFloat, relativeTo textStyle: TextStyle) -> Font {
    .custom(face.rawValue, size: size, relativeTo: textStyle)
  }

  static func literata(_ face: Literata, size: CGFloat, relativeTo textStyle: TextStyle) -> Font {
    .custom(face.rawValue, size: size, relativeTo: textStyle)
  }
}
