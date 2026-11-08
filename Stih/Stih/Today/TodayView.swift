//
//  TodayView.swift
//  Stih
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: TodayFeature.self)
struct TodayView: View {
  @Bindable var store: StoreOf<TodayFeature>

  var body: some View {
    List {
      Group {
        VStack(alignment: .leading, spacing: 0) {
          if self.store.isUnreadableNoticeShown {
            self.unreadableNotice

            FixedHeightSpacer(Constants.noticeToHeader)
          }

          self.header

          FixedHeightSpacer(Constants.headerToCard)

          Group {
            if let poem = self.store.featuredPoem {
              self.card(for: poem)
            } else {
              self.emptyQueue
            }

            FixedHeightSpacer(Constants.cardToCollection)

            if !self.store.collection.isEmpty {
              self.collectionHeader
            }
          }
          .padding(.horizontal, Constants.contentInset)
        }

        ForEach(self.store.collection) { poem in
          Button { send(.didTapPoem(poem.id)) } label: {
            self.row(for: poem)
          }
          .buttonStyle(.plain)
          .padding(.horizontal, Constants.contentInset)
          .swipeActions(allowsFullSwipe: false) {
            Button { send(.didTapDelete(poem.id)) } label: {
              Label("Delete", systemImage: "trash")
            }
            .tint(StihColor.red)
          }
        }

        FixedHeightSpacer(Constants.addButtonSize + Constants.addButtonInset)
      }
      .listRowInsets(EdgeInsets(top: 0, leading: Constants.screenInset, bottom: 0, trailing: Constants.screenInset))
      .listRowSeparator(.hidden)
      .listRowBackground(StihColor.cream)
    }
    .listStyle(.plain)
    .environment(\.defaultMinListRowHeight, 0)
    .scrollContentBackground(.hidden)
    .scrollBounceBehavior(.basedOnSize)
    .background(StihColor.cream)
    .overlay(alignment: .bottomTrailing) {
      self.addButton
    }
    .alert(self.$store.scope(state: \.alert, action: \.alert))
    .onAppear { send(.onAppear) }
  }

  // MARK: - Header

  private var header: some View {
    ViewThatFits(in: .horizontal) {
      HStack(alignment: .top, spacing: 0) {
        self.queueCount
        Spacer(minLength: 0)
        self.settingsButton
      }

      VStack(alignment: .trailing, spacing: 0) {
        self.settingsButton
        self.queueCount
          .frame(maxWidth: .infinity, alignment: .leading)
      }
    }
  }

  private var unreadableNotice: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Stih couldn’t read your saved poems. A copy was kept safely.")
        .font(.literata(.regular, size: Constants.noticeSize, relativeTo: .callout))
        .foregroundStyle(StihColor.ink)
        .fixedSize(horizontal: false, vertical: true)

      Button("OK") { send(.didAcknowledgeUnreadableNotice) }
        .font(.oswald(.medium, size: Constants.actionSize, relativeTo: .body))
        .foregroundStyle(StihColor.red)
        .frame(minHeight: Constants.minTapSize)
        .buttonStyle(.plain)
    }
    .padding(.horizontal, Constants.noticeInset)
    .padding(.top, Constants.noticeInset)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(StihColor.paper)
    .overlay(alignment: .leading) {
      Rectangle()
        .fill(StihColor.red)
        .frame(width: Constants.noticeRuleWidth)
    }
    .accessibilityElement(children: .contain)
  }

  private var queueCount: some View {
    HStack(alignment: .lastTextBaseline, spacing: 0) {
      Text(self.store.queue.count, format: .number)
        .font(.oswald(.semiBold, size: Constants.numeralSize, relativeTo: .largeTitle))
        .accessibilityHidden(true)

      FixedWidthSpacer(Constants.numeralToLabel)

      Text(self.store.queue.count == 1 ? "POEM TO\nREVISIT" : "POEMS TO\nREVISIT")
        .font(.oswald(.regular, size: Constants.labelSize, relativeTo: .caption))
        .tracking(Constants.labelTracking)
        .accessibilityLabel("\(self.store.queue.count) to revisit today")
    }
    .foregroundStyle(StihColor.ink)
    .padding(.leading, Constants.contentInset)
    .accessibilityElement(children: .combine)
    .accessibilityAddTraits(.isHeader)
  }

  private var settingsButton: some View {
    Button("Settings") { send(.didTapSettings) }
      .font(.oswald(.regular, size: Constants.actionSize, relativeTo: .body))
      .foregroundStyle(StihColor.ink)
      .frame(minHeight: Constants.minTapSize)
      .buttonStyle(.plain)
  }

  // MARK: - Card

  private func card(for poem: Poem) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(poem.meta(number: self.store.poems.number(of: poem.id)))
        .font(.oswald(.regular, size: Constants.metaSize, relativeTo: .caption))
        .tracking(Constants.metaTracking)
        .foregroundStyle(StihColor.muted)

      FixedHeightSpacer(Constants.cardGap)

      Text(poem.displayTitle)
        .font(.literata(.semiBold, size: Constants.cardTitleSize, relativeTo: .title2))
        .foregroundStyle(StihColor.ink)

      FixedHeightSpacer(Constants.cardGap)

      VStack(alignment: .leading, spacing: Constants.cardLineSpacing) {
        ForEach(poem.openingLines) { line in
          FlowLayout(spacing: Constants.wordSpacing, lineSpacing: Constants.cardLineSpacing) {
            ForEach(line.words) { word in
              Text(word.text)
                .opacity(word.id == poem.teaserWordID ? 0 : 1)
                .overlay {
                  if word.id == poem.teaserWordID {
                    Rectangle()
                      .fill(StihColor.ink)
                      .frame(height: Constants.hiddenWordHeight)
                  }
                }
            }
          }
        }
      }
      .font(.literata(.regular, size: Constants.verseSize, relativeTo: .body))
      .foregroundStyle(StihColor.ink)
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(poem.teaserAccessibilityLabel)

      FixedHeightSpacer(Constants.linesToButton)

      Button("Revisit") { send(.didTapRevisit) }
        .buttonStyle(BlockButtonStyle(kind: .red))
    }
  }

  private var emptyQueue: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Nothing to revisit today")
        .font(.literata(.semiBold, size: Constants.cardTitleSize, relativeTo: .title2))
        .foregroundStyle(StihColor.ink)

      FixedHeightSpacer(Constants.cardGap)

      Text(self.nextReviewText)
        .font(.literata(.regular, size: Constants.verseSize, relativeTo: .body))
        .foregroundStyle(StihColor.muted)
    }
  }

  private var nextReviewText: String {
    guard let next = self.store.nextReview else { return "Add a poem to begin." }
    guard next != self.store.today.adding(days: 1) else { return "Next revisit tomorrow." }
    return "Next revisit on \(next.date.formatted(Constants.nextReviewFormat))."
  }

  // MARK: - Collection

  private var collectionHeader: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("BY HEART · \(self.store.poems.count)")
        .font(.oswald(.semiBold, size: Constants.labelSize, relativeTo: .caption))
        .tracking(Constants.metaTracking)
        .foregroundStyle(StihColor.ink)
        .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.ruleGap)

      Rectangle()
        .fill(StihColor.ink)
        .frame(height: Constants.headerRuleHeight)
    }
  }

  private func row(for poem: Poem) -> some View {
    HStack(spacing: 0) {
      Text(String(format: "%02d", self.store.poems.number(of: poem.id)))
        .font(.oswald(.medium, size: Constants.rowNumberSize, relativeTo: .title3))
        .fixedSize()
        .frame(minWidth: Constants.rowNumberWidth, alignment: .leading)

      FixedWidthSpacer(Constants.rowNumberToText)

      VStack(alignment: .leading, spacing: 0) {
        Text(poem.displayTitle)
          .font(.literata(.semiBold, size: Constants.rowTitleSize, relativeTo: .body))
          .lineLimit(1)

        FixedHeightSpacer(Constants.rowTitleToLine)

        Text(poem.subtitleLine)
          .font(.literata(.italic, size: Constants.rowLineSize, relativeTo: .footnote))
          .foregroundStyle(StihColor.muted)
          .lineLimit(1)
      }

      Spacer(minLength: 0)
    }
    .foregroundStyle(StihColor.ink)
    .frame(minHeight: Constants.rowHeight)
    .contentShape(Rectangle())
    .overlay(alignment: .bottom) {
      Rectangle()
        .fill(StihColor.rule)
        .frame(height: Constants.rowRuleHeight)
    }
  }

  // MARK: - Add

  private var addButton: some View {
    Button { send(.didTapAdd) } label: {
      Image(systemName: "plus")
        .font(.system(size: Constants.plusSize, weight: .medium))
        .foregroundStyle(StihColor.cream)
        .frame(width: Constants.addButtonSize, height: Constants.addButtonSize)
        .background(StihColor.ink)
    }
    .buttonStyle(.plain)
    .accessibilityLabel("Add a poem")
    .padding(.trailing, Constants.screenInset)
    .padding(.bottom, Constants.addButtonInset)
  }

  private enum Constants {
    static let screenInset: CGFloat = 20
    static let contentInset: CGFloat = 4
    static let minTapSize: CGFloat = 44
    static let headerToCard: CGFloat = 26
    static let cardToCollection: CGFloat = 22
    static let numeralSize: CGFloat = 96
    static let numeralToLabel: CGFloat = 12
    static let labelSize: CGFloat = 13
    static let labelTracking: CGFloat = 1.8
    static let actionSize: CGFloat = 17
    static let metaSize: CGFloat = 12
    static let metaTracking: CGFloat = 2
    static let cardGap: CGFloat = 10
    static let cardTitleSize: CGFloat = 22
    static let verseSize: CGFloat = 17
    static let cardLineSpacing: CGFloat = 8
    static let wordSpacing: CGFloat = 5
    static let hiddenWordHeight: CGFloat = 13
    static let linesToButton: CGFloat = 16
    static let ruleGap: CGFloat = 8
    static let headerRuleHeight: CGFloat = 2
    static let rowRuleHeight: CGFloat = 1
    static let rowHeight: CGFloat = 64
    static let rowNumberSize: CGFloat = 20
    static let rowNumberWidth: CGFloat = 36
    static let rowNumberToText: CGFloat = 12
    static let rowTitleSize: CGFloat = 16
    static let rowTitleToLine: CGFloat = 2
    static let rowLineSize: CGFloat = 13
    static let plusSize: CGFloat = 28
    static let addButtonSize: CGFloat = 64
    static let addButtonInset: CGFloat = 12
    static let noticeSize: CGFloat = 15
    static let noticeInset: CGFloat = 14
    static let noticeRuleWidth: CGFloat = 3
    static let noticeToHeader: CGFloat = 12
    static let nextReviewFormat = Date.FormatStyle(timeZone: .gmt).weekday(.wide).day().month(.wide)
  }
}
