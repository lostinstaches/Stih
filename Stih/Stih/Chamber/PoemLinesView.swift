//
//  PoemLinesView.swift
//  Stih
//

import SwiftUI

struct PoemLinesView: View {
  let lines: [Poem.Line]
  let currentLineIndex: Int
  let maskedWordIDs: Set<Poem.Word.ID>
  let didTapLine: (Int) -> Void

  var body: some View {
    ScrollViewReader { proxy in
      ScrollView {
        VStack(spacing: 0) {
          ForEach(self.lines) { line in
            Text(self.text(for: line))
              .font(.poppins(size: Constants.fontSize, weight: line.id == self.currentLineIndex ? .bold : .regular))
              .foregroundStyle(self.color(for: line))
              .multilineTextAlignment(.center)
              .padding(.vertical, Constants.lineInset)
              .frame(maxWidth: .infinity)
              .contentShape(Rectangle())
              .onTapGesture { self.didTapLine(line.id) }
              .id(line.id)
          }
        }
      }
      .scrollBounceBehavior(.basedOnSize)
      .onChange(of: self.currentLineIndex) { _, index in
        withAnimation {
          proxy.scrollTo(max(index - Constants.linesAboveCurrent, 0), anchor: .top)
        }
      }
    }
  }

  private func text(for line: Poem.Line) -> AttributedString {
    line.words.enumerated().reduce(into: AttributedString()) { text, element in
      let (index, word) = element
      if index > 0 {
        text += AttributedString(" ")
      }
      var run = AttributedString(word.text)
      if self.maskedWordIDs.contains(word.id) {
        run.foregroundColor = .clear
        run.backgroundColor = StihColor.softPeach
      }
      text += run
    }
  }

  private func color(for line: Poem.Line) -> Color {
    if line.id < self.currentLineIndex {
      StihColor.shadowBlack.opacity(Constants.readOpacity)
    } else if line.id == self.currentLineIndex {
      StihColor.shadowBlack
    } else {
      StihColor.shadowBlack.opacity(Constants.followingOpacity)
    }
  }

  private enum Constants {
    static let fontSize: CGFloat = 16
    static let lineInset: CGFloat = 4
    static let linesAboveCurrent = 2
    static let readOpacity: Double = 0.2
    static let followingOpacity: Double = 0.7
  }
}
