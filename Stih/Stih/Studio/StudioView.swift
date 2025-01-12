//
//  StudioView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

// TODO List:
// 1. Too much space on top
// 2. Buttons should stay still when keyboard appears
// 3. We should save the poem
// 4. Fix bindings

public struct StudioView: View {
  @Bindable var store: StoreOf<StudioFeature>
  @Environment(\.safeAreaInsets) private var safeAreaInsets
  @FocusState var focusedField: StudioFeature.State.Field?
  
  public init(store: StoreOf<StudioFeature>) {
    self.store = store
  }
  
  public var body: some View {
    ZStack {
      Color.white
        .ignoresSafeArea()
      
      VStack(spacing: 0) {
        FixedHeightSpacer(self.safeAreaInsets.top)
        
        ZStack {
          HStack {
            FixedWidthSpacer(16)
            
            Button(action: { self.store.send(.didTapBack) }) {
              Image(systemName: "chevron.left")
                .foregroundColor(.black)
                .padding(.leading, 8)
            }
            
            Spacer()
          }
          
          Text("Poem Studio")
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.black)
        }
        
        FixedHeightSpacer(20)
        
        ScrollView {
          VStack(alignment: .leading, spacing: 16) {
            ZStack(alignment: .leading) {
              // Placeholder (shows if empty & not focused)
              if self.store.poemTitle.isEmpty && self.store.focusedField != .poemTitle {
                Text("Enter poem title...")
                  .font(.system(size: 16, weight: .light))
                  .foregroundColor(StihColor.taupeGray) // or .gray
                  .italic()
                  .padding(.all, 16)
              }

              // Actual single-line text field
              TextField("", text: self.$store.poemTitle)
                .font(.system(size: 16))
                .foregroundColor(.black)
                .padding(16)
                .background(Color.clear)
                .focused(self.$focusedField, equals: .poemTitle)
                .bind(self.$store.focusedField, to: self.$focusedField)
                .submitLabel(.done)
                .overlay(
                  RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
            }
            
            Text("Poem")
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(.black)
            
            ZStack(alignment: .topLeading) {
              VStack(alignment: .leading, spacing: 8) {
                if self.store.poemText.isEmpty && self.store.focusedField != .poemText {
                  Text("Paste here your poem text..."
                  )
                  .font(.system(size: 16, weight: .light))
                  .lineLimit(nil)
                  .multilineTextAlignment(.leading)
                }
              }
              .foregroundColor(StihColor.taupeGray)
              .italic()
              .padding(.all, 16)

              TextEditor(text: self.$store.poemText)
                .font(.system(size: 16))
                .foregroundColor(.black)
                .frame(height: 144)
                .padding(.all, 16)
                .background(Color.clear)
                .scrollContentBackground(.hidden)
                .focused(self.$focusedField, equals: .poemText)
                .bind(self.$store.focusedField, to: self.$focusedField)
                .submitLabel(.done)
                .overlay(
                  RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
            }
          }
        }
        
        FixedHeightSpacer(20)
        
        Button(action: { self.store.send(.didTapSaveAndStart) }) {
          Text("Save and Start Practicing")
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(StihColor.tomato)
            .cornerRadius(8)
        }
        
        FixedHeightSpacer(12)
        
        Button(action: { self.store.send(.didTapSaveAndReturn) }) {
          Text("Save and Return")
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.black)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
              RoundedRectangle(cornerRadius: 8)
                .stroke(StihColor.taupeGray, lineWidth: 1)
            )
        }
        
        FixedHeightSpacer(self.safeAreaInsets.bottom)
      }
      .padding(.horizontal, 20)
    }
  }
}
