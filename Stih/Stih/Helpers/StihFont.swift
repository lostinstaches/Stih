//
//  StihFont.swift
//  Stih
//
//  Created by Igor Katselenbogen on 22/02/25.
//

import Foundation
import SwiftUI
import UIKit

private enum StihFont: String {
  case poppinsMedium = "Poppins-Medium"
  case poppinsRegular = "Poppins-Regular"
  case poppinsBold = "Poppins-Bold"
  case libreBaskervilleRegular = "LibreBaskerville-Regular"
  case libreBaskervilleBold = "LibreBaskerville-Bold"
}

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

  public static func libreBaskerville(size: CGFloat, weight: Font.Weight) -> Font {
    switch weight {
    case .bold: return Font.custom(StihFont.libreBaskervilleBold.rawValue, size: size)
    case .regular: return Font.custom(StihFont.libreBaskervilleRegular.rawValue, size: size)
    default: return Font.custom(StihFont.libreBaskervilleRegular.rawValue, size: size)
    }
  }
  
  public static func poppins(size: CGFloat, weight: Font.Weight) -> Font {
    switch weight {
    case .medium: return Font.custom(StihFont.poppinsMedium.rawValue, size: size)
    case .regular: return Font.custom(StihFont.poppinsRegular.rawValue, size: size)
    case .bold: return Font.custom(StihFont.poppinsBold.rawValue, size: size)
    default: return Font.custom(StihFont.poppinsRegular.rawValue, size: size)
    }
  }
}

extension UIFont {
  public static func poppins(size: CGFloat, weight: UIFont.Weight) -> UIFont {
    switch weight {
    case .medium: return UIFont(name: StihFont.poppinsMedium.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    case .regular: return UIFont(name: StihFont.poppinsRegular.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    case .bold: return UIFont(name: StihFont.poppinsBold.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    default: return UIFont(name: StihFont.poppinsRegular.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    }
  }
}
