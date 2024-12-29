//
//  LibraryView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//


import ComposableArchitecture
import SwiftUI

public struct LibraryView: View {
  @Bindable var store: StoreOf<LibraryFeature>
  
  public init(store: StoreOf<LibraryFeature>) {
    self.store = store
  }
  
  public var body: some View {
    ZStack {
      Color.black
      
      Button(action: { self.store.send(.didTapCreate) }) {
        HStack(alignment: .center, spacing: 8) {
          Image(systemName: "hand.raised.fill")
          Text("Add the project")
            .fontWeight(.semibold)
        }
        .frame(width: 343, alignment: .center)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Color(red: 0, green: 0.46, blue: 1))
        .cornerRadius(100)
        .overlay(
          RoundedRectangle(cornerRadius: 100)
            .inset(by: 0.5)
            .stroke(Color.black.opacity(0.15), lineWidth: 1)
        )
        .foregroundColor(.white)
      }
    }
    .ignoresSafeArea()
    .navigationDestination(item: self.$store.scope(state: \.destination?.studio, action: \.destination.studio)) { store in
      StudioView(store: store)
        .navigationBarBackButtonHidden(true)
    }
  }
}
