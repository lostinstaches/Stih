//
//  StihColor.swift
//  Stih
//
//  Created by Igor Katselenbogen on 21/12/24.
//

import SwiftUI

/// This structure initializes a SwiftUI `Color` using a color name.
public struct StihColor {
  /// The SwiftUI color instance.
  public let color: Color

  /// Public initializer
  public init(_ name: String) {
    self.color = Color(name)
  }
}

extension StihColor {
  public static var tomato: Color {
    StihColor("Tomato").color
  }
  
  public static var taupeGray: Color {
    StihColor("TaupeGray").color
  }
  
  public static var softIvory: Color {
    StihColor("SoftIvory").color
  }
  
  public static var shadowBlack: Color {
    StihColor("ShadowBlack").color
  }
  
  public static var honeyMist: Color {
    StihColor("HoneyMist").color
  }
  
  public static var softPeach: Color {
    StihColor("SoftPeach").color
  }
}
