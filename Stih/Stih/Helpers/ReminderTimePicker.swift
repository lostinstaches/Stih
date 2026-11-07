//
//  ReminderTimePicker.swift
//  Stih
//

import SwiftUI

struct ReminderTimePicker: View {
  let selection: ReminderTime?
  let unselected: Color
  let height: CGFloat
  let didSelect: (ReminderTime) -> Void

  var body: some View {
    HStack(spacing: Constants.spacing) {
      ForEach(ReminderTime.allCases, id: \.self) { time in
        Button { self.didSelect(time) } label: {
          VStack(spacing: 0) {
            Text(time.clock)
              .font(.oswald(.semiBold, size: Constants.timeSize, relativeTo: .title3))

            FixedHeightSpacer(Constants.timeToLabel)

            Text(time.label)
              .font(.oswald(.regular, size: Constants.labelSize, relativeTo: .caption2))
              .tracking(Constants.labelTracking)
          }
          .foregroundStyle(time == self.selection ? StihColor.cream : StihColor.ink)
          .frame(maxWidth: .infinity, minHeight: self.height)
          .background(time == self.selection ? StihColor.ink : self.unselected)
          .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(time == self.selection ? .isSelected : [])
      }
    }
  }

  private enum Constants {
    static let spacing: CGFloat = 8
    static let timeSize: CGFloat = 18
    static let timeToLabel: CGFloat = 2
    static let labelSize: CGFloat = 10
    static let labelTracking: CGFloat = 1.2
  }
}
