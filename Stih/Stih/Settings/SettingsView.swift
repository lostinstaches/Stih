//
//  SettingsView.swift
//  Stih
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: SettingsFeature.self)
struct SettingsView: View {
  @Bindable var store: StoreOf<SettingsFeature>

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 0) {
        SheetHeader(
          title: "Settings",
          leading: nil,
          trailing: SheetHeader.Item(title: "Done", isEnabled: true, action: { send(.didTapDone) })
        )
        .padding(.horizontal, Constants.rowInset)

        FixedHeightSpacer(Constants.sectionGap)

        self.section("DAILY") {
          self.reminder
          self.divider
          self.poemsPerDay
        }

        FixedHeightSpacer(Constants.sectionGap)

        self.section("ABOUT") {
          self.link("How Stih works") { send(.didTapHowItWorks) }
          self.divider
          self.link("Send feedback") { send(.didTapFeedback) }
          self.divider
          self.link("Privacy") { send(.didTapPrivacy) }
        }

        FixedHeightSpacer(Constants.sectionGap)

        Button { send(.didTapReset) } label: {
          Text("Reset all progress")
            .font(.literata(.regular, size: Constants.rowSize, relativeTo: .body))
            .foregroundStyle(StihColor.red)
            .frame(maxWidth: .infinity, minHeight: Constants.rowHeight, alignment: .leading)
            .padding(.horizontal, Constants.rowInset)
            .background(StihColor.paper)
        }
        .buttonStyle(.plain)

        FixedHeightSpacer(Constants.sectionGap)

        Text("STIH · VERSION \(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")")
          .font(.oswald(.regular, size: Constants.labelSize, relativeTo: .caption))
          .tracking(Constants.labelTracking)
          .foregroundStyle(StihColor.mutedStrong)
          .frame(maxWidth: .infinity)
      }
      .foregroundStyle(StihColor.ink)
      .padding(.horizontal, Constants.screenInset)
      .padding(.bottom, Constants.sectionGap)
    }
    .background(StihColor.sheet)
    .alert(self.$store.scope(state: \.destination?.alert, action: \.destination.alert))
    .sheet(isPresented: self.isShowing(.privacy)) {
      PrivacyView()
    }
    .sheet(isPresented: self.isShowing(.howItWorks)) {
      ScrollView {
        HowItWorksView()
          .padding(Constants.howItWorksInset)
      }
      .background(StihColor.cream)
      .presentationDragIndicator(.visible)
    }
  }

  private func isShowing(_ destination: SettingsFeature.Destination.State) -> Binding<Bool> {
    Binding(get: { self.store.destination == destination }, set: { _ in send(.didDismissSheet) })
  }

  // MARK: - Daily

  private var reminder: some View {
    VStack(alignment: .leading, spacing: 0) {
      Button { send(.didTapReminder, animation: .default) } label: {
        HStack(spacing: 0) {
          Text("Reminder")
            .font(.literata(.regular, size: Constants.rowSize, relativeTo: .body))

          Spacer(minLength: 0)

          Text(self.store.reminder?.clock ?? "Off")
            .font(.oswald(.regular, size: Constants.valueSize, relativeTo: .body))
            .foregroundStyle(self.store.reminderRow == .collapsed ? StihColor.ink : StihColor.red)
        }
        .frame(minHeight: Constants.rowHeight)
        .contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityValue(self.store.reminder?.clock ?? "Off")
      .accessibilityHint(self.store.reminderRow == .collapsed ? "Shows the reminder times" : "Collapses the reminder times")

      if self.store.reminderRow != .collapsed {
        VStack(alignment: .leading, spacing: 0) {
          FixedHeightSpacer(Constants.expandedTopGap)

          ReminderTimePicker(
            selection: self.store.reminder,
            unselected: StihColor.sheet,
            height: Constants.timeHeight,
            didSelect: { send(.didSelectReminder($0)) }
          )

          if self.store.reminderRow == .notificationsOff {
            FixedHeightSpacer(Constants.expandedGap)

            Text("Notifications are off for Stih in iOS Settings")
              .font(.literata(.regular, size: Constants.noticeSize, relativeTo: .footnote))
              .foregroundStyle(StihColor.mutedStrong)
              .fixedSize(horizontal: false, vertical: true)

            Button("Open Settings") { send(.didTapOpenSettings) }
              .font(.oswald(.regular, size: Constants.actionSize, relativeTo: .body))
              .foregroundStyle(StihColor.red)
              .frame(minHeight: Constants.minTapSize)
              .buttonStyle(.plain)
          } else if self.store.reminder != nil {
            FixedHeightSpacer(Constants.expandedGap)

            Button("Turn off reminders") { send(.didTapTurnOffReminder) }
              .font(.oswald(.regular, size: Constants.actionSize, relativeTo: .body))
              .foregroundStyle(StihColor.red)
              .frame(minHeight: Constants.minTapSize)
              .buttonStyle(.plain)
          }

          FixedHeightSpacer(Constants.expandedBottomGap)
        }
      }
    }
    .padding(.horizontal, Constants.rowInset)
  }

  private var poemsPerDay: some View {
    HStack(spacing: 0) {
      Text("Poems per day")
        .font(.literata(.regular, size: Constants.rowSize, relativeTo: .body))

      Spacer(minLength: 0)

      Button { send(.didTapFewer) } label: {
        Text("−").frame(width: Constants.stepperWidth, height: Constants.minTapSize)
      }
      .disabled(self.store.poemsPerDay.fewer == nil)
      .accessibilityLabel("Fewer")

      Text(self.store.poemsPerDay.rawValue, format: .number)
        .frame(width: Constants.stepperValueWidth)
        .accessibilityLabel("\(self.store.poemsPerDay.rawValue) poems per day")

      Button { send(.didTapMore) } label: {
        Text("+").frame(width: Constants.stepperWidth, height: Constants.minTapSize)
      }
      .disabled(self.store.poemsPerDay.more == nil)
      .accessibilityLabel("More")
    }
    .buttonStyle(StepperButtonStyle())
    .font(.oswald(.regular, size: Constants.valueSize, relativeTo: .body))
    .frame(minHeight: Constants.rowHeight)
    .padding(.horizontal, Constants.rowInset)
  }

  // MARK: - Building blocks

  private func section(_ title: String, @ViewBuilder rows: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(title)
        .font(.oswald(.medium, size: Constants.labelSize, relativeTo: .caption))
        .tracking(Constants.labelTracking)
        .padding(.leading, Constants.rowInset)
        .accessibilityAddTraits(.isHeader)

      FixedHeightSpacer(Constants.labelToRows)

      VStack(alignment: .leading, spacing: 0, content: rows)
        .background(StihColor.paper)
    }
  }

  private func link(_ title: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
      HStack(spacing: 0) {
        Text(title)
          .font(.literata(.regular, size: Constants.rowSize, relativeTo: .body))

        Spacer(minLength: 0)

        Image(systemName: "chevron.right")
          .font(.system(size: Constants.chevronSize, weight: .medium))
          .accessibilityHidden(true)
      }
      .frame(minHeight: Constants.rowHeight)
      .padding(.horizontal, Constants.rowInset)
      .contentShape(Rectangle())
    }
    .buttonStyle(.plain)
  }

  private var divider: some View {
    Rectangle()
      .fill(StihColor.track)
      .frame(height: Constants.dividerHeight)
  }

  private enum Constants {
    static let screenInset: CGFloat = 16
    static let rowInset: CGFloat = 16
    static let sectionGap: CGFloat = 24
    static let labelSize: CGFloat = 12
    static let labelTracking: CGFloat = 2
    static let labelToRows: CGFloat = 8
    static let rowSize: CGFloat = 17
    static let rowHeight: CGFloat = 52
    static let valueSize: CGFloat = 16
    static let actionSize: CGFloat = 15
    static let noticeSize: CGFloat = 15
    static let minTapSize: CGFloat = 44
    static let chevronSize: CGFloat = 13
    static let dividerHeight: CGFloat = 1
    static let expandedTopGap: CGFloat = 4
    static let expandedGap: CGFloat = 4
    static let expandedBottomGap: CGFloat = 8
    static let timeHeight: CGFloat = 60
    static let stepperWidth: CGFloat = 36
    static let stepperValueWidth: CGFloat = 28
    static let howItWorksInset: CGFloat = 24
  }
}

private struct StepperButtonStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    StepperButton(configuration: configuration)
  }
}

private struct StepperButton: View {
  let configuration: ButtonStyle.Configuration
  @Environment(\.isEnabled) private var isEnabled

  var body: some View {
    self.configuration.label
      .background(StihColor.sheet)
      .opacity(self.isEnabled ? (self.configuration.isPressed ? Constants.pressedOpacity : 1) : Constants.disabledOpacity)
  }

  private enum Constants {
    static let pressedOpacity: Double = 0.6
    static let disabledOpacity: Double = 0.35
  }
}

private struct PrivacyView: View {
  var body: some View {
    Text("Stih stores your poems on this device only.")
      .font(.literata(.regular, size: Constants.fontSize, relativeTo: .body))
      .foregroundStyle(StihColor.ink)
      .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
      .padding(Constants.inset)
      .presentationDetents([.fraction(Constants.detent)])
      .presentationDragIndicator(.visible)
      .presentationBackground(StihColor.cream)
  }

  private enum Constants {
    static let fontSize: CGFloat = 17
    static let inset: CGFloat = 24
    static let detent: CGFloat = 0.25
  }
}
