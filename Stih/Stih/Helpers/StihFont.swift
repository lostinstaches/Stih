//
//  StihFont.swift
//  Stih
//
//  Created by Igor Katselenbogen on 22/02/25.
//

import Foundation
import SwiftUI
import UIKit

fileprivate enum StihFont: String, Equatable, CaseIterable {
  case poppinsMedium = "Poppins-Medium"
  case poppinsRegular = "Poppins-Regular"
  case poppinsBold = "Poppins-Bold"
  case libreBaskervilleRegular = "LibreBaskerville-Regular"
  case libreBaskervilleBold = "LibreBaskerville-Bold"
  case libreBaskervilleItalic = "LibreBaskerville-Italic"
}

extension Font {
  /// This function initializes all the custom fonts in the application
  /// It should be called only once during app launching.
  public static func loadCustomFonts() {
    for font in StihFont.allCases {
      UIFont.loadCustomFont(name: font.rawValue, withExtension: "ttf")
    }
  }
}

extension UIFont {
  fileprivate static func loadCustomFont(name: String, withExtension ext: String, bundle: Bundle = .main) {
    guard let url = bundle.url(forResource: name, withExtension: ext) else {
      print("Failed to locate font file in bundle.")
      return
    }

    guard let fontDataProvider = CGDataProvider(url: url as CFURL) else {
      print("Failed to create data provider for font.")
      return
    }

    guard let font = CGFont(fontDataProvider) else {
      print("Failed to create CGFont from data provider.")
      return
    }

    var error: Unmanaged<CFError>?
    if !CTFontManagerRegisterGraphicsFont(font, &error) {
      print("Failed to register font: \(String(describing: error))")
    }
  }
}

extension Font {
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
  public static func libreBaskerville(size: CGFloat, weight: UIFont.Weight) -> UIFont {
    switch weight {
    case .bold: return UIFont(name: StihFont.libreBaskervilleBold.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    case .regular: return UIFont(name: StihFont.libreBaskervilleRegular.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    default: return UIFont(name: StihFont.libreBaskervilleRegular.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    }
  }
  
  public static func poppins(size: CGFloat, weight: UIFont.Weight) -> UIFont {
    switch weight {
    case .medium: return UIFont(name: StihFont.poppinsMedium.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    case .regular: return UIFont(name: StihFont.poppinsRegular.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    case .bold: return UIFont(name: StihFont.poppinsBold.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    default: return UIFont(name: StihFont.poppinsRegular.rawValue, size: size) ?? .systemFont(ofSize: size, weight: weight)
    }
  }
}
