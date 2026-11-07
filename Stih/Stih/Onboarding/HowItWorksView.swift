//
//  HowItWorksView.swift
//  Stih
//

import SwiftUI

struct HowItWorksView: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("How it works")
        .font(.literata(.semiBold, size: Constants.titleSize, relativeTo: .largeTitle))
        .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.titleToSteps)

      self.step(1, title: "Keep the poems you love") {
        Text("Paste your own, or start from the classics.")
      }

      FixedHeightSpacer(Constants.stepGap)

      self.step(2, title: "Each day, a few come back with words missing") {
        FlowLayout(spacing: Constants.wordSpacing, lineSpacing: 0) {
          ForEach(["That", "perches", "in", "the"], id: \.self) { Text($0) }
          Text("soul,")
            .opacity(0)
            .overlay(alignment: .leading) {
              Rectangle()
                .fill(StihColor.red)
                .frame(width: Constants.gapWidth, height: Constants.gapHeight)
            }
            .accessibilityLabel("hidden word")
        }
      }

      FixedHeightSpacer(Constants.stepGap)

      self.step(3, title: "Say them, then check") {
        Text("Knew it, almost, or forgot — Stih decides when each poem should come back.")
      }
    }
    .foregroundStyle(StihColor.ink)
  }

  private func step(_ number: Int, title: String, @ViewBuilder detail: () -> some View) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 0) {
      Text(number, format: .number)
        .font(.oswald(.semiBold, size: Constants.numeralSize, relativeTo: .largeTitle))
        .frame(width: Constants.numeralWidth, alignment: .leading)
        .accessibilityHidden(true)

      FixedWidthSpacer(Constants.numeralToText)

      VStack(alignment: .leading, spacing: 0) {
        Text(title)
          .font(.literata(.semiBold, size: Constants.stepTitleSize, relativeTo: .title3))
          .fixedSize(horizontal: false, vertical: true)

        FixedHeightSpacer(Constants.stepTitleToDetail)

        detail()
          .font(.literata(.regular, size: Constants.detailSize, relativeTo: .subheadline))
          .foregroundStyle(StihColor.mutedStrong)
          .fixedSize(horizontal: false, vertical: true)
      }
    }
    .accessibilityElement(children: .combine)
  }

  private enum Constants {
    static let titleSize: CGFloat = 30
    static let titleToSteps: CGFloat = 20
    static let stepGap: CGFloat = 30
    static let numeralSize: CGFloat = 56
    static let numeralWidth: CGFloat = 44
    static let numeralToText: CGFloat = 12
    static let stepTitleSize: CGFloat = 19
    static let stepTitleToDetail: CGFloat = 4
    static let detailSize: CGFloat = 15
    static let wordSpacing: CGFloat = 4
    static let gapWidth: CGFloat = 40
    static let gapHeight: CGFloat = 11
  }
}
