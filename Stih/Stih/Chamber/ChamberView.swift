//
//  ChamberView.swift
//  Stih
//
//  Created by Sereja on 30/12/2024.
//

import SwiftUI
import ComposableArchitecture

public struct ChamberView: View {
  let store: StoreOf<ChamberFeature>
  
  public init(store: StoreOf<ChamberFeature>) {
    self.store = store
  }
  
  public var body: some View {
    WithViewStore(self.store, observe: { $0 }) { viewStore in
      ZStack {
        // Dark (black) background
        Color.black
          .ignoresSafeArea()
        
        VStack {
          Spacer(minLength: 40)
          
          // A ScrollView with ScrollViewReader to programmatically scroll
          ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
              VStack(spacing: 12) {
                ForEach(Array(viewStore.lines.enumerated()), id: \.offset) { index, line in
                  Text(line)
                    // Current line is bigger
                    .font(index == viewStore.currentLineIndex ? .title2 : .body)
                    // Color depends on whether it's past, current, or future
                    .foregroundColor(color(for: index, current: viewStore.currentLineIndex))
                    .id(index)
                }
              }
              .padding(.horizontal, 16)
            }
            // Whenever the current line changes,
            // we scroll so that the current line is the 3rd line from top.
//            .onChange(of: viewStore.currentLineIndex) {
//              withAnimation(.easeInOut) {
//                // We want to leave exactly 2 lines above.
//                let targetIndex = max(viewStore.currentLineIndex - 2, 0)
//                proxy.scrollTo(targetIndex)
//              }
//            }
          }
          .scrollPosition(id: .init(get: { viewStore.scrollPosition }, set: { _ in }), anchor: .top) // FIXME: I tried to make it scrollable when the current line changes. onChange modifier above just doesn't work idk why and this doesn't work as well
          
          Spacer()
          
          // Bottom bar with controls
          HStack {
            // Play/Pause button
            Button {
              viewStore.send(.playPauseButtonTapped)
            } label: {
              Image(systemName: viewStore.isPlaying ? "pause.fill" : "play.fill")
                .font(.title)
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
            }
            .padding(.leading, 20)
            
            Spacer()
            
            // Vertical stack for up/down buttons
            VStack {
              Button {
                viewStore.send(.prevButtonTapped)
              } label: {
                Image(systemName: "chevron.up.circle.fill")
                  .resizable()
                  .frame(width: 40, height: 40)
                  .foregroundColor(.white)
              }
              .padding(.bottom, 16)
              
              Button {
                viewStore.send(.nextButtonTapped)
              } label: {
                Image(systemName: "chevron.down.circle.fill")
                  .resizable()
                  .frame(width: 40, height: 40)
                  .foregroundColor(.white)
              }
            }
            .padding(.trailing, 20)
          }
          .padding(.bottom, 30)
        }
      }
    }
  }
  
  /// A helper function that returns a color depending on line status
  private func color(for index: Int, current: Int) -> Color {
    if index < current {
      // Already "read" lines - darker gray
      return Color.gray.opacity(0.7)
    } else if index == current {
      // Current line - white
      return Color.white
    } else {
      // Future (unread) lines - lighter gray
      return Color.gray
    }
  }
}

// MARK: - Preview

#if DEBUG
struct ChamberView_Previews: PreviewProvider {
  static var previews: some View {
    ChamberView(
      store: Store(
        initialState: ChamberFeature.State(
          lines: [
            "Я помню чудное мгновенье:",
            "Передо мной явилась ты,",
            "Как мимолётное виденье,",
            "Как гений чистой красоты.",
            "В томленьях грусти безнадежной,",
            "В тревогах шумной суеты,",
            "Звучал мне долго голос нежный,",
            "И снились милые черты.",
            "Шли годы. Бурь порыв мятежный",
            "Рассеял прежние мечты,",
            "И я забыл твой голос нежный,",
            "Твои небесные черты.",
          ],
          currentLineIndex: 0,
          isPlaying: false
        ),
        reducer: { ChamberFeature() }
      )
    )
  }
}
#endif
