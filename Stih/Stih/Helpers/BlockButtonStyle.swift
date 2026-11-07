//
//  BlockButtonStyle.swift
//  Stih
//

import SwiftUI

struct BlockButtonStyle: ButtonStyle {
  let kind: Kind

  enum Kind {
    case red
    case ink
    case outlined
  }

  func makeBody(configuration: Configuration) -> some View {
    BlockButton(configuration: configuration, kind: self.kind)
  }
}

private struct BlockButton: View {
  let configuration: ButtonStyle.Configuration
  let kind: BlockButtonStyle.Kind
  @Environment(\.isEnabled) private var isEnabled

  var body: some View {
    self.configuration.label
      .font(.oswald(.medium, size: Constants.fontSize, relativeTo: .headline))
      .tracking(Constants.tracking)
      .foregroundStyle(self.foreground)
      .frame(maxWidth: .infinity, minHeight: Constants.minHeight)
      .background(self.background)
      .overlay {
        if self.kind == .outlined {
          Rectangle().strokeBorder(StihColor.ink, lineWidth: Constants.borderWidth)
        }
      }
      .contentShape(Rectangle())
      .opacity(self.isEnabled ? (self.configuration.isPressed ? Constants.pressedOpacity : 1) : Constants.disabledOpacity)
  }

  private var foreground: Color {
    switch self.kind {
    case .red, .ink: StihColor.cream
    case .outlined: StihColor.ink
    }
  }

  private var background: Color {
    switch self.kind {
    case .red: StihColor.red
    case .ink: StihColor.ink
    case .outlined: .clear
    }
  }

  private enum Constants {
    static let fontSize: CGFloat = 18
    static let tracking: CGFloat = 0.7
    static let minHeight: CGFloat = 50
    static let borderWidth: CGFloat = 1.5
    static let pressedOpacity: Double = 0.75
    static let disabledOpacity: Double = 0.35
  }
}
