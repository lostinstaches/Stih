//
//  StihApp.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import SwiftUI

@main
struct StihApp: App {
  var body: some Scene {
    WindowGroup {
      AppView(store: .init(
        initialState: .init()) {
          AppFeature()
        }
      )
      .preferredColorScheme(.dark)
    }
  }
}
