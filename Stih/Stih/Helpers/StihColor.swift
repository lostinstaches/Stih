//
//  StihColor.swift
//  Stih
//
//  Created by Igor Katselenbogen on 21/12/24.
//

import SwiftUI

enum StihColor {
  static let cream = Color(hex: 0xF1E8D6)
  static let paper = Color(hex: 0xFBF7EE)
  static let sheet = Color(hex: 0xE9DEC9)
  static let track = Color(hex: 0xE3D7C1)
  static let ink = Color(hex: 0x1B1714)
  static let red = Color(hex: 0xC8231A)
  static let muted = Color(hex: 0x6A6055)
  static let mutedStrong = Color(hex: 0x4A433B)
  static let mutedSoft = Color(hex: 0x9A8F80)
  static let rule = Color(hex: 0xCDBFA6)

  static let tomato = Color("Tomato")
  static let taupeGray = Color("TaupeGray")
  static let softIvory = Color("SoftIvory")
  static let shadowBlack = Color("ShadowBlack")
  static let honeyMist = Color("HoneyMist")
  static let softPeach = Color("SoftPeach")
}

private extension Color {
  init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255
    )
  }
}
