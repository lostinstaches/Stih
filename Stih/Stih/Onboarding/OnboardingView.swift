//
//  OnboardingView.swift
//  Stih
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: OnboardingFeature.self)
struct OnboardingView: View {
  @Bindable var store: StoreOf<OnboardingFeature>

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      self.topBar

      switch self.store.page {
      case .why(let headline):
        self.why(headline)

      case .how:
        FixedHeightSpacer(Constants.barToTitle)
        HowItWorksView()
        Spacer(minLength: Constants.contentToButton)
        Button("Choose my first poems") { send(.didTapNext, animation: .default) }
          .buttonStyle(BlockButtonStyle(kind: .ink))

      case .poems:
        self.poems
      }
    }
    .foregroundStyle(StihColor.ink)
    .padding(.horizontal, Constants.screenInset)
    .padding(.bottom, Constants.bottomInset)
    .background(StihColor.cream)
    .sheet(item: self.$store.scope(state: \.studio, action: \.studio)) { store in
      StudioView(store: store)
        .presentationDragIndicator(.visible)
    }
  }

  // MARK: - Top bar

  private var topBar: some View {
    HStack(spacing: 0) {
      switch self.store.page {
      case .why:
        Image("Mark")
          .resizable()
          .frame(width: Constants.markSize, height: Constants.markSize)
          .accessibilityLabel("Stih")

      case .how, .poems:
        Button { send(.didTapBack, animation: .default) } label: {
          Image(systemName: "chevron.left")
            .font(.system(size: Constants.chevronSize, weight: .medium))
            .frame(width: Constants.minTapSize, height: Constants.minTapSize, alignment: .leading)
        }
        .accessibilityLabel("Back")
      }

      Spacer(minLength: 0)

      Button("Skip") { send(.didTapSkip) }
        .font(.oswald(.regular, size: Constants.actionSize, relativeTo: .body))
        .frame(minWidth: Constants.minTapSize, minHeight: Constants.minTapSize, alignment: .trailing)
    }
    .buttonStyle(.plain)
    .frame(minHeight: Constants.minTapSize)
  }

  // MARK: - Why

  private func why(_ headline: OnboardingFeature.State.Headline) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      FixedHeightSpacer(Constants.barToHeadline)

      FlowLayout(spacing: Constants.headlineWordSpacing, lineSpacing: Constants.headlineLineSpacing) {
        ForEach(["A", "poem", "you", "know", "by"], id: \.self) { Text($0) }

        switch headline {
        case .hidden:
          Button { send(.didTapHiddenWord, animation: .default) } label: {
            Rectangle()
              .fill(StihColor.red)
              .frame(width: Constants.gapWidth, height: Constants.gapHeight)
          }
          .buttonStyle(.plain)
          .accessibilityLabel("Reveal the hidden word")

        case .revealed:
          Text("heart")
            .foregroundStyle(StihColor.red)
            .transition(.opacity)
        }

        ForEach(["goes", "everywhere", "with", "you."], id: \.self) { Text($0) }
      }
      .font(.literata(.semiBold, size: Constants.headlineSize, relativeTo: .largeTitle))
      .accessibilityElement(children: .contain)
      .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.headlineToBody)

      Text("On a walk, in a queue, at three in the morning. But poems slip away quietly when we stop saying them.")
        .font(.literata(.regular, size: Constants.bodySize, relativeTo: .body))
        .foregroundStyle(StihColor.mutedStrong)
        .lineSpacing(Constants.bodyLineSpacing)
        .fixedSize(horizontal: false, vertical: true)

      FixedHeightSpacer(Constants.paragraphGap)

      Text("Stih brings yours back, a few lines a day.")
        .font(.literata(.regular, size: Constants.bodySize, relativeTo: .body))
        .foregroundStyle(StihColor.mutedStrong)
        .lineSpacing(Constants.bodyLineSpacing)

      FixedHeightSpacer(Constants.headlineToBody)

      Text(headline == .revealed ? "That’s the whole idea." : "Guess the missing word, then tap the red gap.")
        .font(.oswald(.regular, size: Constants.hintSize, relativeTo: .subheadline))
        .tracking(Constants.hintTracking)

      Spacer(minLength: Constants.contentToButton)

      Button("How it works") { send(.didTapNext, animation: .default) }
        .buttonStyle(BlockButtonStyle(kind: .ink))
    }
  }

  // MARK: - Poems

  private var poems: some View {
    VStack(alignment: .leading, spacing: 0) {
      FixedHeightSpacer(Constants.barToTitle)

      Text("Which poems do you know?")
        .font(.literata(.semiBold, size: Constants.titleSize, relativeTo: .largeTitle))
        .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.titleToSubtitle)

      Text("Pick a few to start. You can add your own any time.")
        .font(.literata(.regular, size: Constants.subtitleSize, relativeTo: .body))
        .foregroundStyle(StihColor.mutedStrong)

      FixedHeightSpacer(Constants.subtitleToList)

      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          ForEach(self.store.starters) { starter in
            if starter.id != self.store.starters.first?.id {
              Rectangle()
                .fill(StihColor.track)
                .frame(height: Constants.dividerHeight)
            }
            self.row(for: starter)
          }
        }
        .background(StihColor.paper)

        FixedHeightSpacer(Constants.listToPaste)

        Button("+ Paste my own poem") { send(.didTapPasteOwn) }
          .font(.oswald(.regular, size: Constants.pasteSize, relativeTo: .body))
          .frame(maxWidth: .infinity, minHeight: Constants.minTapSize, alignment: .leading)
          .buttonStyle(.plain)
      }
      .scrollBounceBehavior(.basedOnSize)

      FixedHeightSpacer(Constants.listToPaste)

      Button(self.store.startCount == 1 ? "Start with 1 poem" : "Start with \(self.store.startCount) poems") {
        send(.didTapStart)
      }
      .buttonStyle(BlockButtonStyle(kind: .red))
      .disabled(self.store.startCount == 0)
    }
  }

  private func row(for starter: StarterPoem) -> some View {
    let isPicked = self.store.picked.contains(starter.id)
    return Button { send(.didTapStarter(starter.id)) } label: {
      HStack(spacing: 0) {
        Rectangle()
          .fill(isPicked ? StihColor.ink : .clear)
          .overlay(Rectangle().strokeBorder(StihColor.ink, lineWidth: Constants.borderWidth))
          .frame(width: Constants.checkSize, height: Constants.checkSize)

        FixedWidthSpacer(Constants.checkToText)

        VStack(alignment: .leading, spacing: 0) {
          Text(starter.title)
            .font(.literata(.semiBold, size: Constants.rowTitleSize, relativeTo: .body))

          FixedHeightSpacer(Constants.rowTitleToAuthor)

          Text(starter.author)
            .font(.literata(.regular, size: Constants.rowAuthorSize, relativeTo: .footnote))
            .foregroundStyle(StihColor.mutedStrong)
        }

        Spacer(minLength: 0)
      }
      .padding(.horizontal, Constants.rowInset)
      .padding(.vertical, Constants.rowVerticalInset)
      .frame(minHeight: Constants.rowHeight)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(isPicked ? .isSelected : [])
  }

  private enum Constants {
    static let screenInset: CGFloat = 24
    static let bottomInset: CGFloat = 12
    static let minTapSize: CGFloat = 44
    static let markSize: CGFloat = 36
    static let chevronSize: CGFloat = 20
    static let actionSize: CGFloat = 17
    static let barToHeadline: CGFloat = 72
    static let barToTitle: CGFloat = 24
    static let headlineSize: CGFloat = 34
    static let headlineWordSpacing: CGFloat = 8
    static let headlineLineSpacing: CGFloat = 0
    static let gapWidth: CGFloat = 104
    static let gapHeight: CGFloat = 28
    static let headlineToBody: CGFloat = 28
    static let bodySize: CGFloat = 17
    static let bodyLineSpacing: CGFloat = 6
    static let paragraphGap: CGFloat = 14
    static let hintSize: CGFloat = 15
    static let hintTracking: CGFloat = 0.6
    static let contentToButton: CGFloat = 24
    static let titleSize: CGFloat = 30
    static let titleToSubtitle: CGFloat = 10
    static let subtitleSize: CGFloat = 16
    static let subtitleToList: CGFloat = 24
    static let dividerHeight: CGFloat = 1
    static let listToPaste: CGFloat = 16
    static let pasteSize: CGFloat = 16
    static let checkSize: CGFloat = 22
    static let checkToText: CGFloat = 12
    static let borderWidth: CGFloat = 1.5
    static let rowTitleSize: CGFloat = 16
    static let rowTitleToAuthor: CGFloat = 2
    static let rowAuthorSize: CGFloat = 13
    static let rowInset: CGFloat = 16
    static let rowVerticalInset: CGFloat = 8
    static let rowHeight: CGFloat = 64
  }
}
