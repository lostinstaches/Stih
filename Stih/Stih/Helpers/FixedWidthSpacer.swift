//
//  FixedWidthSpacer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 21/12/24.
//

import SwiftUI

public struct FixedWidthSpacer: View {
  let width: CGFloat

  public init(_ width: CGFloat) {
    self.width = width
  }

  public var body: some View {
    Spacer().frame(width: self.width)
  }
}
