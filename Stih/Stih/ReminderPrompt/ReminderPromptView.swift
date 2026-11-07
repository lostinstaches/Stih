//
//  ReminderPromptView.swift
//  Stih
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: ReminderPromptFeature.self)
struct ReminderPromptView: View {
  let store: StoreOf<ReminderPromptFeature>

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("FIRST POEM REVISITED")
        .font(.oswald(.regular, size: Constants.labelSize, relativeTo: .caption))
        .tracking(Constants.labelTracking)
        .foregroundStyle(StihColor.mutedStrong)

      FixedHeightSpacer(Constants.gap)

      Text("Same time tomorrow?")
        .font(.literata(.semiBold, size: Constants.titleSize, relativeTo: .title))
        .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.gap)

      Text("One quiet reminder a day, with the line that’s fading. Nothing else.")
        .font(.literata(.regular, size: Constants.bodySize, relativeTo: .body))
        .foregroundStyle(StihColor.mutedStrong)
        .fixedSize(horizontal: false, vertical: true)

      FixedHeightSpacer(Constants.gap)

      ReminderTimePicker(
        selection: self.store.time,
        unselected: StihColor.paper,
        height: Constants.timeHeight,
        didSelect: { send(.didSelectTime($0)) }
      )

      FixedHeightSpacer(Constants.gap)

      Button("Remind me at \(self.store.time.clock)") { send(.didTapRemind) }
        .buttonStyle(BlockButtonStyle(kind: .red))

      FixedHeightSpacer(Constants.buttonGap)

      Button("Not now") { send(.didTapNotNow) }
        .font(.oswald(.regular, size: Constants.actionSize, relativeTo: .body))
        .frame(maxWidth: .infinity, minHeight: Constants.minTapSize)
        .buttonStyle(.plain)
    }
    .foregroundStyle(StihColor.ink)
    .padding(.horizontal, Constants.screenInset)
    .padding(.top, Constants.topInset)
    .frame(maxHeight: .infinity, alignment: .top)
    .background(StihColor.cream)
    .presentationDetents([.medium])
    .presentationDragIndicator(.visible)
  }

  private enum Constants {
    static let screenInset: CGFloat = 24
    static let topInset: CGFloat = 32
    static let gap: CGFloat = 18
    static let buttonGap: CGFloat = 4
    static let labelSize: CGFloat = 12
    static let labelTracking: CGFloat = 2
    static let titleSize: CGFloat = 26
    static let bodySize: CGFloat = 16
    static let actionSize: CGFloat = 16
    static let timeHeight: CGFloat = 72
    static let minTapSize: CGFloat = 44
  }
}
