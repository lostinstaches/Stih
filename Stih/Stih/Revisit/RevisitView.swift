//
//  RevisitView.swift
//  Stih
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: RevisitFeature.self)
struct RevisitView: View {
  let store: StoreOf<RevisitFeature>

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      self.header
        .padding(.horizontal, Constants.screenInset)
        .dynamicTypeSize(...Constants.maxChromeTypeSize)

      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          FixedHeightSpacer(Constants.headerToMeta)

          Text(self.store.poem.meta(number: self.store.poems.number(of: self.store.poem.id)))
            .font(.oswald(.regular, size: Constants.metaSize, relativeTo: .caption))
            .tracking(Constants.metaTracking)
            .foregroundStyle(StihColor.muted)

          FixedHeightSpacer(Constants.metaToTitle)

          Text(self.store.poem.displayTitle)
            .font(.literata(.semiBold, size: Constants.titleSize, relativeTo: .title))
            .foregroundStyle(StihColor.ink)
            .accessibilityAddTraits(.isHeader)

          FixedHeightSpacer(Constants.titleToLines)

          self.lines

          FixedHeightSpacer(Constants.linesToRecall)
        }
        .padding(.horizontal, Constants.contentInset)
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      .scrollBounceBehavior(.basedOnSize)
      .mask {
        VStack(spacing: 0) {
          Color.black
          LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
            .frame(height: Constants.scrollFade)
        }
      }
      .padding(.horizontal, Constants.screenInset)

      FixedHeightSpacer(Constants.scrollToRecall)

      self.recall
        .padding(.horizontal, Constants.screenInset + Constants.contentInset)
        .dynamicTypeSize(...Constants.maxChromeTypeSize)

      FixedHeightSpacer(Constants.recallToToolbar)

      self.toolbar
        .dynamicTypeSize(...Constants.maxChromeTypeSize)
    }
    .background(StihColor.cream)
    .sensoryFeedback(.selection, trigger: self.store.level)
    .sensoryFeedback(.impact(weight: .light), trigger: self.store.stage) { _, stage in
      guard case .answered = stage else { return false }
      return true
    }
  }

  // MARK: - Header

  private var header: some View {
    HStack(alignment: .top, spacing: 0) {
      Button { send(.didTapBack) } label: {
        Image(systemName: "chevron.left")
          .font(.system(size: Constants.chevronSize, weight: .medium))
          .foregroundStyle(StihColor.ink)
          .frame(width: Constants.minTapSize, height: Constants.minTapSize)
      }
      .buttonStyle(.plain)
      .accessibilityLabel("Back")

      Spacer(minLength: 0)

      HStack(spacing: 0) {
        Text("HIDE")
          .font(.oswald(.regular, size: Constants.captionSize, relativeTo: .caption2))
          .tracking(Constants.metaTracking)
          .foregroundStyle(StihColor.muted)
          .accessibilityHidden(true)

        FixedWidthSpacer(Constants.levelToCaption)

        HStack(spacing: 0) {
          ForEach(HidingLevel.allCases, id: \.self) { level in
            Button { send(.didSelectLevel(level)) } label: {
              Text(level.name)
                .font(.oswald(.semiBold, size: Constants.levelSize, relativeTo: .body))
                .foregroundStyle(level == self.store.level ? StihColor.cream : StihColor.ink)
                .padding(.horizontal, Constants.levelLabelInset)
                .frame(minWidth: Constants.minTapSize, minHeight: Constants.levelHeight)
                .background(level == self.store.level ? StihColor.red : .clear, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(level.accessibilityLabel)
            .accessibilityAddTraits(level == self.store.level ? .isSelected : [])
          }
        }
        .padding(Constants.levelInset)
        .background(StihColor.track, in: Capsule())
        .disabled(self.store.isAnswered)
      }
      .accessibilityElement(children: .contain)
      .accessibilityLabel("Hidden words")
    }
  }

  // MARK: - Lines

  private var lines: some View {
    let revealOrder = self.store.revealOrder
    return VStack(alignment: .leading, spacing: 0) {
      ForEach(self.store.poem.lines) { line in
        if line.id > 0 {
          FixedHeightSpacer(line.stanza == self.store.poem.lines[line.id - 1].stanza ? Constants.lineGap : Constants.stanzaGap)
        }

        HStack(alignment: .firstTextBaseline, spacing: 0) {
          Text(String(format: "%02d", line.id + 1))
            .font(.oswald(line.id == self.store.cursor ? .semiBold : .regular, size: Constants.metaSize, relativeTo: .caption))
            .tracking(Constants.numberTracking)
            .foregroundStyle(line.id == self.store.cursor ? StihColor.red : StihColor.mutedSoft)
            .fixedSize()
            .frame(minWidth: Constants.numberWidth, alignment: .leading)
            .accessibilityHidden(true)

          FixedWidthSpacer(Constants.numberToLine)

          FlowLayout(spacing: Constants.wordSpacing, lineSpacing: Constants.wrapSpacing) {
            ForEach(line.words) { word in
              RevisitWordView(
                word: word,
                isMasked: self.store.state.isMasked(word.id),
                color: self.color(of: word, in: line),
                blockColor: line.id == self.store.cursor ? StihColor.red : StihColor.ink,
                revealOrder: revealOrder[word.id] ?? 0,
                didTapHidden: { send(.didTapHiddenWord(word.id)) }
              )
            }
          }
          .font(.literata(line.id == self.store.cursor ? .semiBold : .regular, size: Constants.verseSize, relativeTo: .body))
        }
      }
    }
  }

  private func color(of word: Poem.Word, in line: Poem.Line) -> Color {
    if line.id < self.store.cursor {
      StihColor.mutedSoft
    } else if line.id == self.store.cursor, self.store.hidden.contains(word.id) {
      StihColor.red
    } else {
      StihColor.ink
    }
  }

  // MARK: - Recall

  private var recall: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("DID YOU KNOW IT?")
        .font(.oswald(.regular, size: Constants.metaSize, relativeTo: .caption))
        .tracking(Constants.metaTracking)
        .foregroundStyle(StihColor.muted)
        .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.labelToButtons)

      switch self.store.stage {
      case .answered(let answer):
        HStack(spacing: 0) {
          Text(answer.verdict.summary)
            .font(.literata(.regular, size: Constants.verseSize, relativeTo: .body))
            .foregroundStyle(StihColor.ink)

          Spacer(minLength: Constants.buttonSpacing)

          Button("Undo") { send(.didTapUndo) }
            .font(.oswald(.medium, size: Constants.actionSize, relativeTo: .body))
            .foregroundStyle(StihColor.ink)
            .frame(minWidth: Constants.minTapSize, minHeight: Constants.minTapSize)
            .buttonStyle(.plain)
        }
        .frame(minHeight: Constants.buttonHeight)

      case .reciting, .checking:
        HStack(spacing: Constants.buttonSpacing) {
          Button("Knew it") { send(.didTapRecall(.knewIt)) }
            .buttonStyle(BlockButtonStyle(kind: .ink))
          Button("Almost") { send(.didTapRecall(.almost)) }
            .buttonStyle(BlockButtonStyle(kind: .outlined))
          Button("Forgot") { send(.didTapRecall(.forgot)) }
            .buttonStyle(BlockButtonStyle(kind: .outlined))
        }
        .disabled(self.store.stage == .reciting)
        .accessibilityHint(self.store.stage == .reciting ? "Play to the last line or reveal the poem first" : "")
      }
    }
  }

  // MARK: - Toolbar

  private var toolbar: some View {
    HStack(spacing: 0) {
      Button("From top") { send(.didTapFromTop) }
        .accessibilityLabel("Start from the first line")
        .frame(maxWidth: .infinity, alignment: .leading)

      Button { send(.didTapPlay) } label: {
        Image(systemName: self.store.playback == .playing ? "pause.fill" : "play.fill")
          .font(.system(size: Constants.playIconSize))
          .foregroundStyle(StihColor.cream)
          .frame(width: Constants.playSize, height: Constants.playSize)
          .background(StihColor.red, in: Circle())
      }
      .accessibilityLabel(self.store.playback == .playing ? "Pause" : "Play")

      Button(self.store.isRevealed ? "Hide" : "Reveal") { send(.didTapReveal) }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }
    .buttonStyle(.plain)
    .font(.oswald(.regular, size: Constants.actionSize, relativeTo: .body))
    .foregroundStyle(StihColor.ink)
    .frame(minHeight: Constants.minTapSize)
    .padding(.horizontal, Constants.toolbarInset)
    .padding(.top, Constants.toolbarTopInset)
    .background {
      StihColor.cream
        .overlay(alignment: .top) {
          Rectangle()
            .fill(StihColor.rule)
            .frame(height: Constants.ruleHeight)
        }
        .ignoresSafeArea(edges: .bottom)
    }
  }

  private enum Constants {
    static let screenInset: CGFloat = 20
    static let contentInset: CGFloat = 4
    static let minTapSize: CGFloat = 44
    static let chevronSize: CGFloat = 20
    static let levelSize: CGFloat = 15
    static let levelHeight: CGFloat = 38
    static let levelInset: CGFloat = 3
    static let levelToCaption: CGFloat = 4
    static let captionSize: CGFloat = 11
    static let levelLabelInset: CGFloat = 12
    static let headerToMeta: CGFloat = 4
    static let metaSize: CGFloat = 12
    static let metaTracking: CGFloat = 2
    static let metaToTitle: CGFloat = 6
    static let titleSize: CGFloat = 28
    static let titleToLines: CGFloat = 22
    static let lineGap: CGFloat = 10
    static let stanzaGap: CGFloat = 26
    static let numberTracking: CGFloat = 1
    static let numberWidth: CGFloat = 20
    static let numberToLine: CGFloat = 12
    static let wordSpacing: CGFloat = 5
    static let wrapSpacing: CGFloat = 4
    static let verseSize: CGFloat = 17
    static let linesToRecall: CGFloat = 32
    static let scrollFade: CGFloat = 32
    static let scrollToRecall: CGFloat = 16
    static let labelToButtons: CGFloat = 10
    static let buttonSpacing: CGFloat = 8
    static let buttonHeight: CGFloat = 50
    static let recallToToolbar: CGFloat = 16
    static let actionSize: CGFloat = 17
    static let playSize: CGFloat = 52
    static let playIconSize: CGFloat = 20
    static let toolbarInset: CGFloat = 24
    static let toolbarTopInset: CGFloat = 8
    static let ruleHeight: CGFloat = 1
    static let maxChromeTypeSize = DynamicTypeSize.xxxLarge
  }
}

private extension HidingLevel {
  var name: String {
    switch self {
    case .few: "Few"
    case .more: "More"
    case .all: "All"
    }
  }

  var accessibilityLabel: String {
    switch self {
    case .few: "Few words hidden"
    case .more: "More words hidden"
    case .all: "All words hidden"
    }
  }
}
