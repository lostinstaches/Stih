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
      case .chamber(let store):
        ChamberView(store: store)
          .toolbar(.hidden)
        
      case .studio(let store):
        StudioView(store: store)
          .toolbar(.hidden)
      }
    }
  }
}
