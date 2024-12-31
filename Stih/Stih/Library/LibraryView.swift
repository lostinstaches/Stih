//
//  LibraryView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

// MARK: - Mock Data Model

import ComposableArchitecture
import SwiftUI

public struct LibraryView: View {
  @Bindable var store: StoreOf<LibraryFeature>
  @Environment(\.safeAreaInsets) private var safeAreaInsets
  
  public init(store: StoreOf<LibraryFeature>) {
    self.store = store
  }
  
  public var body: some View {
    ZStack {
      Color.white
      
      VStack(spacing: 16) {
        FixedHeightSpacer(self.safeAreaInsets.top + 20)
        
        VStack(spacing: 8) {
          Text("Stih")
            .font(.system(size: 48, weight: .bold))
            .foregroundColor(.black)
          
          Text("Enjoy the world, enjoy the poems!")
            .font(.system(size: 16))
            .foregroundColor(.black)
            .multilineTextAlignment(.center)
            .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .frame(height: UIScreen.main.bounds.height * 0.2)
        .cornerRadius(12)
        .overlay(
          RoundedRectangle(cornerRadius: 12)
            .stroke(Color.black, lineWidth: 3)
        )
        .padding(.horizontal)
        .padding(.top, 16)
        
        Button(action: { self.store.send(.didTapCreate)} ) {
          HStack {
            Image(systemName: "plus")
            Text("Add New Poem")
              .font(.system(size: 16, weight: .semibold))
          }
          .foregroundColor(.white)
          .padding()
          .frame(maxWidth: .infinity)
          .background(StihColor.tomato)
          .cornerRadius(8)
        }
        .padding(.horizontal)
        .padding(.top, 16)
        
        ScrollView {
          LazyVGrid(columns: [
            GridItem(.fixed((UIScreen.main.bounds.width - 48) / 2), spacing: 16),
            GridItem(.fixed((UIScreen.main.bounds.width - 48) / 2), spacing: 16),
          ], spacing: 16
          ) {
            ForEach(self.store.poems, id: \.id) { poem in
              PoemCell(poem: poem)
                .contentShape(Rectangle())
                .onTapGesture { self.store.send(.didTapOnPoem(poem.id)) }
            }
          }
          .padding()
        }
        
        Spacer(minLength: 0)
      }
    }
    .ignoresSafeArea()
    .navigationDestination(item: self.$store.scope(state: \.destination?.studio, action: \.destination.studio)) { store in
      StudioView(store: store)
        .navigationBarBackButtonHidden(true)
    }
  }
}

// MARK: - Poem Cell

struct PoemCell: View {
  private let poem: Poem
  
  init(poem: Poem) {
    self.poem = poem
  }
  
  var body: some View {
    VStack {
      Text(poem.title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Untitled")
        .font(.system(size: 16, weight: .medium))
        .foregroundColor(.black)
        .multilineTextAlignment(.center)
        .padding(8)
    }
    .frame(width: (UIScreen.main.bounds.width - 48) / 2, height: (UIScreen.main.bounds.width - 48) / 2)
    .background(Color(white: 0.95))
    .cornerRadius(12)
  }
}
