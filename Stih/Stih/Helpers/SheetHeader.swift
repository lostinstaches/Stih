//
//  SheetHeader.swift
//  Stih
//

import SwiftUI

struct SheetHeader: View {
  let title: String
  let leading: Item?
  let trailing: Item

  struct Item {
    let title: String
    let isEnabled: Bool
    let action: () -> Void
  }

  var body: some View {
    HStack(spacing: 0) {
      ZStack(alignment: .leading) {
        Color.clear
        if let leading = self.leading {
          Button(leading.title, action: leading.action)
            .disabled(!leading.isEnabled)
        }
      }
      .frame(maxWidth: .infinity, maxHeight: Constants.height)

      Text(self.title)
        .font(.oswald(.semiBold, size: Constants.fontSize, relativeTo: .headline))
        .accessibilityAddTraits(.isHeader)

      Button(self.trailing.title, action: self.trailing.action)
        .font(.oswald(.semiBold, size: Constants.fontSize, relativeTo: .headline))
        .disabled(!self.trailing.isEnabled)
        .opacity(self.trailing.isEnabled ? 1 : Constants.disabledOpacity)
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
    .buttonStyle(.plain)
    .font(.oswald(.regular, size: Constants.fontSize, relativeTo: .headline))
    .foregroundStyle(StihColor.ink)
    .frame(minHeight: Constants.height)
    .padding(.top, Constants.topInset)
  }

  private enum Constants {
    static let fontSize: CGFloat = 17
    static let height: CGFloat = 44
    static let topInset: CGFloat = 16
    static let disabledOpacity: Double = 0.35
  }
}
