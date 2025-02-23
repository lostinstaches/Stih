//
//  StihFont.swift
//  Stih
//
//  Created by Igor Katselenbogen on 22/02/25.
//

import Foundation
import SwiftUI

extension Font {
  public enum StihFont: String, Equatable, CaseIterable {
    case poppinsMedium = "Poppins-Medium"
    case poppinsRegular = "Poppins-Regular"
    case libreBaskervilleRegular = "LibreBaskerville-Regular"
    case libreBaskervilleBold = "LibreBaskerville-Bold"
    case libreBaskervilleItalic = "LibreBaskerville-Italic"
  }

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
    
    print("POC - font", font)
    print("POC - error", error)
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
    default: return Font.custom(StihFont.poppinsRegular.rawValue, size: size)
    }
  }
}
