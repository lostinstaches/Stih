//
//  StihApp.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

@main
struct StihApp: App {
  @MainActor static let store = Store(initialState: AppFlow.State()) {
    AppFlow()
  }
  
  var body: some Scene {
    WindowGroup {
      AppFlowView(store: Self.store)
        .preferredColorScheme(.light)
    }
  }
}
