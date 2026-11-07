//
//  AppFlowView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

struct AppFlowView: View {
  @Bindable var store: StoreOf<AppFlow>
  
  var body: some View {
    NavigationStack(path: self.$store.scope(state: \.path, action: \.path)) {
      TodayView(store: self.store.scope(state: \.today, action: \.today))
        .toolbar(.hidden)
    } destination: { pathStore in
      switch pathStore.case {
      case .revisit(let store):
        RevisitView(store: store)
          .toolbar(.hidden)
      }
    }
    .sheet(item: self.$store.scope(state: \.destination?.studio, action: \.destination.studio)) { store in
      StudioView(store: store)
        .presentationDragIndicator(.visible)
    }
    .fullScreenCover(item: self.$store.scope(state: \.destination?.onboarding, action: \.destination.onboarding)) { store in
      OnboardingView(store: store)
    }
    .sheet(isPresented: Binding(get: { self.store.destination == .howItWorks }, set: { _ in self.store.send(.destination(.dismiss)) })) {
      ScrollView {
        HowItWorksView()
          .padding(Constants.howItWorksInset)
      }
      .background(StihColor.cream)
      .presentationDragIndicator(.visible)
    }
    .sheet(item: self.$store.scope(state: \.destination?.reminderPrompt, action: \.destination.reminderPrompt)) { store in
      ReminderPromptView(store: store)
    }
    .sheet(item: self.$store.scope(state: \.destination?.settings, action: \.destination.settings)) { store in
      SettingsView(store: store)
        .presentationDragIndicator(.visible)
    }
  }

  private enum Constants {
    static let howItWorksInset: CGFloat = 24
  }
}
