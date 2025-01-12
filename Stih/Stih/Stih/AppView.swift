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
  
  @ViewBuilder
  var rootView: some View {
    switch self.store.root {
    case .library:
      if let store = store.scope(state: \.root.library, action: \.root.library) {
        LibraryView(store: store)
      }
    }
  }
  
  public var body: some View {
    NavigationStack(path: self.$store.scope(state: \.path, action: \.path)) {
      self.rootView
    } destination: { store in
      Group {
        switch store.case {
        case .studio(let store):
          StudioView(store: store)
          
        case .chamber(let store):
          ChamberView(store: store)
        }
      }
      .toolbar(.hidden)
    }
  }
}
