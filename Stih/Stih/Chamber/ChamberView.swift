//
//  ChamberView.swift
//  Stih
//
//  Created by Sereja on 30/12/2024.
//

import SwiftUI
import ComposableArchitecture

public struct ChamberView: View {
  @Bindable var store: StoreOf<ChamberFeature>
  @Environment(\.safeAreaInsets) private var safeAreaInsets
  
  public init(store: StoreOf<ChamberFeature>) {
    self.store = store
  }
  
  public var body: some View {
    ZStack {
      Color.white
      
      VStack(spacing: 0) {
        FixedHeightSpacer(self.safeAreaInsets.top + 20)
        
        ZStack {
          HStack {
            Button(action: { self.store.send(.didTapBack) }) {
              Image(systemName: "chevron.left")
                .foregroundColor(.black)
            }
            Spacer()
          }
          
          Text(self.store.title)
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.black)
        }
        
        FixedHeightSpacer(20)
        
        ScrollViewReader { proxy in
          ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
              ForEach(Array(self.store.lines.enumerated()), id: \.offset) { index, line in
                Text(line)
                  .font(index == self.store.currentLineIndex ? .title2 : .body)
                  .foregroundColor(self.color(for: index, current: self.store.currentLineIndex))
                  .id(index)
              }
            }
            .padding(.horizontal, 8)
          }
          .scrollPosition(
            id: .init(get: { self.store.scrollPosition }, set: { _ in }),
            anchor: .top
          )
        }
        .background(Color.clear)
        
        FixedHeightSpacer(12)
        
        HStack {
          Button {
            self.store.send(.didTapPlayButton)
          } label: {
            Image(systemName: self.store.isPlaying ? "pause.fill" : "play.fill")
              .font(.title)
              .foregroundColor(.white)
              .frame(width: 44, height: 44)
              .background(StihColor.tomato)
              .cornerRadius(22)
          }
          .padding(.leading, 20)
          
          Spacer()
          
          VStack {
            Button {
              self.store.send(.didTapPreviousButton)
            } label: {
              Image(systemName: "chevron.up.circle.fill")
                .resizable()
                .frame(width: 40, height: 40)
                .foregroundColor(.black)
            }
            .padding(.bottom, 16)
            
            Button {
              self.store.send(.didTapNextButton)
            } label: {
              Image(systemName: "chevron.down.circle.fill")
                .resizable()
                .frame(width: 40, height: 40)
                .foregroundColor(.black)
            }
          }
          .padding(.trailing, 20)
        }
        
        FixedHeightSpacer(self.safeAreaInsets.bottom)
      }
      .padding(.horizontal, 20)
    }
    .ignoresSafeArea()
  }
  
  private func color(for index: Int, current: Int) -> Color {
    if index < current {
      return StihColor.taupeGray.opacity(0.6)
    } else if index == current {
      return .black
    } else {
      return StihColor.taupeGray
    }
  }
}
