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
      StihColor.softIvory
      
      VStack(spacing: 0) {
        FixedHeightSpacer(self.safeAreaInsets.top + 12)
        
        Text("STIH")
          .foregroundColor(StihColor.shadowBlack).opacity(0.3)
          .font(.poppins(size: 16, weight: .medium))
        
        FixedHeightSpacer(20)

        HStack(alignment: .top, spacing: 0) {
          FixedWidthSpacer(20)
          
          VStack(alignment: .leading) {
            Text("Enjoy the world,\nenjoy the poems!")
              .font(.libreBaskerville(size: 16, weight: .bold))
              .foregroundColor(StihColor.shadowBlack)
              .multilineTextAlignment(.leading)
              .lineSpacing(6)
            
            FixedHeightSpacer(8)
            
            Text("Personalize your learning experience and make poetry a part of your life.")
              .font(.poppins(size: 12, weight: .regular))
              .foregroundColor(StihColor.shadowBlack).opacity(0.7)
              .multilineTextAlignment(.leading)
              .lineSpacing(4)
          }
          .frame(maxWidth: 164)
          
          Spacer()
        }
        .frame(height: 160)
        .frame(maxWidth: .infinity)
        .background(StihColor.honeyMist)
        .cornerRadius(12)
        .overlay {
            GeometryReader { geometry in
              HStack {
                Spacer ()
                Image("library-books-intro")
                  .resizable()
                  .aspectRatio(contentMode: .fit)
                  .offset(x: 0, y: -14)
              }
            }
          }
        .padding(.horizontal, 16)
        
        FixedHeightSpacer(24)
        
        Text("POEMS")
          .foregroundColor(StihColor.shadowBlack).opacity(0.3)
          .font(.poppins(size: 16, weight: .medium))
        
        FixedHeightSpacer(16)
        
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
        }
        
        FixedHeightSpacer(12)
        
        HStack {
          Spacer()
          
          ZStack {
            Circle()
              .fill(StihColor.tomato)
              .frame(width: 82, height: 82)
            
            Image(systemName: "plus")
              .font(.system(size: 24, weight: .medium))
              .foregroundColor(.white)
          }
          .onTapGesture { self.store.send(.didTapCreate) }
        }
        .padding(.horizontal, 14)
        
        
        FixedHeightSpacer(self.safeAreaInsets.bottom + 12)
      }
    }
    .ignoresSafeArea()
  }
}

// MARK: - Poem Cell

struct PoemCell: View {
  private let poem: Poem
  
  init(poem: Poem) {
    self.poem = poem
  }
  
  var body: some View {
    VStack(alignment: .center, spacing: 0) {
      Spacer()
      
      Text(self.poem.formattedCreationDate)
        .font(.poppins(size: 12, weight: .medium))
        .foregroundColor(StihColor.shadowBlack).opacity(0.3)
      Spacer()
      
      Text(self.poem.formattedTitle)
        .font(.libreBaskerville(size: 16, weight: .bold))
        .foregroundColor(StihColor.shadowBlack)
        .multilineTextAlignment(.center)
        .padding(.horizontal, 12)
      
      Spacer()
      
      Text(self.poem.formattedAuthor)
        .font(.poppins(size: 12, weight: .medium))
        .foregroundColor(StihColor.shadowBlack).opacity(0.3)
      
      Spacer()
    }
    .frame(width: (UIScreen.main.bounds.width - 14 * 2 - 12) / 2, height: 124)
    .background(.clear)
    .cornerRadius(8)
    .overlay(
      RoundedRectangle(cornerRadius: 8)
        .stroke(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
    )
  }
}
