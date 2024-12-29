//
//  AppView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

public struct AppView: View {
  @Bindable var store: StoreOf<AppFeature>
  
  public init(store: StoreOf<AppFeature>) {
    self.store = store
  }
  
  public var body: some View {
    VStack {
      switch self.store.root {
      case .library:
        if let store = store.scope(state: \.root.library, action: \.root.library) {
          NavigationStack {
            LibraryView(store: store)
          }
        }
      }
    }
  }
}
