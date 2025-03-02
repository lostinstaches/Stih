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
      StihColor.softIvory
      
      VStack(spacing: 0) {
        FixedHeightSpacer(self.safeAreaInsets.top + 20)
        
        ZStack {
          HStack {
            Button(action: { self.store.send(.didTapBack) }) {
              ZStack {
                Circle()
                  .strokeBorder(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                  .background {
                    Circle()
                      .fill(.clear)
                  }
                  .frame(width: 40, height: 40)
                
                Image(systemName: "arrow.left")
                  .font(.system(size: 16, weight: .medium))
                  .foregroundColor(StihColor.shadowBlack)
              }
            }
            
            Spacer()
          }
          
          Text("POEM")
            .font(.poppins(size: 16, weight: .medium))
            .foregroundColor(StihColor.shadowBlack).opacity(0.3)
        }
        
        FixedHeightSpacer(20)
        
        Text(self.store.title)
          .font(.libreBaskerville(size: 20, weight: .bold))
          .font(.system(size: 24, weight: .bold))
          .foregroundColor(StihColor.shadowBlack)
        
        FixedHeightSpacer(20)
        
        PoemFlowSwiftUI(
          model: self.store.poemFlowVM,
          didTapLine: { self.store.send(.didTapLine($0)) }
        )
        
        FixedHeightSpacer(12)
        
        HStack(alignment: .lastTextBaseline, spacing: 8) {
          Button(action: { self.store.send(.didTapPlayButton) }) {
            Image(systemName: self.store.isPlaying ? "pause.fill" : "play.fill")
              .font(.system(size: 20))
          }
          .foregroundColor(.white)
          .frame(width: 40, height: 40)
          .background(StihColor.tomato)
          .cornerRadius(20)
          
          Button(action: { self.store.send(.didTapRestartButton) }) {
            ZStack {
              Circle()
                .strokeBorder(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                .background {
                  Circle()
                    .fill(.clear)
                }
                .frame(width: 40, height: 40)
              
              Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 20))
            }
          }
          .foregroundColor(StihColor.shadowBlack)
          .frame(width: 40, height: 40)
          .background(.clear)
          .cornerRadius(20)
          
          Button(action: { self.store.send(.didTapHideControl) }) {
            ZStack {
              Circle()
                .strokeBorder(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                .background {
                  Circle()
                    .fill(.clear)
                }
                .frame(width: 40, height: 40)
              
              Image(systemName: self.store.shouldHideSomeWords ? "eye.slash.fill" : "eye.fill")
                .font(.system(size: 20))
            }
          }
          .foregroundColor(StihColor.shadowBlack)
          .frame(width: 40, height: 40)
          .background(.clear)
          .cornerRadius(20)
                    
          Spacer()
          
          VStack {
            Button(action: { self.store.send(.didTapPreviousButton) }) {
              ZStack {
                Circle()
                  .strokeBorder(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                  .background {
                    Circle()
                      .fill(.clear)
                  }
                  .frame(width: 40, height: 40)
                
                Image(systemName: "arrow.up")
                  .font(.system(size: 16, weight: .medium))
              }
            }
            .foregroundColor(StihColor.shadowBlack)
            .frame(width: 40, height: 40)
            .background(.clear)
            .cornerRadius(20)
            
            Button(action: {  self.store.send(.didTapNextButton) }) {
              ZStack {
                Circle()
                  .strokeBorder(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                  .background {
                    Circle()
                      .fill(.clear)
                  }
                  .frame(width: 40, height: 40)
                
                Image(systemName: "arrow.down")
                  .font(.system(size: 16, weight: .medium))
              }
            }
            .foregroundColor(StihColor.shadowBlack)
            .frame(width: 40, height: 40)
            .background(.clear)
            .cornerRadius(20)
          }
        }
        
        FixedHeightSpacer(self.safeAreaInsets.bottom)
      }
      .padding(.horizontal, 16)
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


struct PoemFlowSwiftUI: UIViewRepresentable {
  let model: PoemFlowVM
  let didTapLine: (Int) -> Void
  
  func makeUIView(context: Context) -> PoemFlowView {
    let view = PoemFlowView()
    view.didTapLine = self.didTapLine
    return view
  }
  
  func updateUIView(_ uiView: PoemFlowView, context: Context) {
    uiView.model = self.model
  }
}
