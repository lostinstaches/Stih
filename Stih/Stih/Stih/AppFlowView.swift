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
    .sheet(item: self.$store.scope(state: \.destination?.reminderPrompt, action: \.destination.reminderPrompt)) { store in
      ReminderPromptView(store: store)
    }
    .sheet(item: self.$store.scope(state: \.destination?.settings, action: \.destination.settings)) { store in
      SettingsView(store: store)
        .presentationDragIndicator(.visible)
    }
  }
}
