//
//  RevisitWordView.swift
//  Stih
//

import SwiftUI

struct RevisitWordView: View {
  let word: Poem.Word
  let isMasked: Bool
  let color: Color
  let blockColor: Color
  let revealOrder: Int
  let didTapHidden: () -> Void
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var size = CGSize.zero

  var body: some View {
    Text(self.word.text)
      .foregroundStyle(self.color)
      .opacity(self.isMasked ? 0 : 1)
      .offset(y: self.isMasked ? Constants.rise : 0)
      .animation(self.animation(.easeOut(duration: Constants.inkDuration), after: Constants.inkDelay), value: self.isMasked)
      .overlay {
        Rectangle()
          .fill(self.blockColor)
          .frame(height: Constants.blockHeight)
          .scaleEffect(x: self.isMasked ? 1 : 0, y: 1, anchor: .trailing)
          .animation(self.animation(Constants.wipe, after: 0), value: self.isMasked)
      }
      .onGeometryChange(for: CGSize.self) { $0.size } action: { self.size = $0 }
      .padding(.horizontal, self.horizontalOutset)
      .padding(.vertical, self.verticalOutset)
      .contentShape(Rectangle())
      .onTapGesture {
        if self.isMasked {
          self.didTapHidden()
        }
      }
      .padding(.horizontal, -self.horizontalOutset)
      .padding(.vertical, -self.verticalOutset)
      .accessibilityLabel(self.isMasked ? "Hidden word" : self.word.text)
      .accessibilityHint(self.isMasked ? "Shows this word" : "")
      .accessibilityAddTraits(self.isMasked ? .isButton : [])
  }

  private var horizontalOutset: CGFloat {
    max(Constants.minOutset, (Constants.minTapSize - self.size.width) / 2)
  }

  private var verticalOutset: CGFloat {
    max(0, (Constants.minTapSize - self.size.height) / 2)
  }

  private func animation(_ animation: Animation, after delay: Double) -> Animation? {
    guard !self.isMasked, !self.reduceMotion else { return nil }
    return animation.delay(Double(min(self.revealOrder, Constants.maxStaggeredWords)) * Constants.stagger + delay)
  }

  private enum Constants {
    static let blockHeight: CGFloat = 13
    static let rise: CGFloat = 3
    static let wipe = Animation.timingCurve(0.2, 0.7, 0.2, 1, duration: 0.42)
    static let inkDuration: Double = 0.36
    static let inkDelay: Double = 0.22
    static let stagger: Double = 0.07
    static let maxStaggeredWords = 12
    static let minTapSize: CGFloat = 44
    static let minOutset: CGFloat = 4
  }
}
