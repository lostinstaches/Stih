//
//  StudioView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

public struct StudioView: View {
  @Bindable var store: StoreOf<StudioFeature>
  
  public init(store: StoreOf<StudioFeature>) {
    self.store = store
  }
  
  public var body: some View {
    ZStack {
      Color.pink.opacity(0.4)
    }
  }
}
