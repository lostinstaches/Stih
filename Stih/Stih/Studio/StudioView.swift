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
  @Environment(\.safeAreaInsets) private var safeAreaInsets
  @FocusState var focusedField: StudioFeature.State.Field?
  @State private var keyboardHeight: CGFloat = 0
  
  public init(store: StoreOf<StudioFeature>) {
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
          
          Text("Poem Studio")
            .font(.system(size: 24, weight: .bold))
            .foregroundColor(.black)
        }
        
        FixedHeightSpacer(20)
        VStack(alignment: .leading, spacing: 16) {
          
          if self.store.focusedField != .poemText {
            Text("Title")
              .font(.system(size: 16, weight: .semibold))
              .foregroundColor(.black)
            
            ZStack(alignment: .leading) {
              if self.store.poemTitle.isEmpty && self.store.focusedField != .poemTitle {
                Text("Enter poem title...")
                  .font(.system(size: 16, weight: .light))
                  .foregroundColor(StihColor.taupeGray)
                  .italic()
                  .padding(.all, 16)
              }
              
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
          }
          
          Text("Poem")
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.black)
          
          ZStack(alignment: .topLeading) {
            if self.store.poemText.isEmpty && self.store.focusedField != .poemText {
              Text("Paste here your poem text...")
                .font(.system(size: 16, weight: .light))
                .foregroundColor(StihColor.taupeGray)
                .italic()
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            
            TextEditor(text: self.$store.poemText)
              .font(.system(size: 16))
              .foregroundColor(.black)
              .frame(
                maxHeight: self.store.focusedField == .poemText
                ? UIScreen.main.bounds.height - keyboardHeight - safeAreaInsets.top - 150
                : UIScreen.main.bounds.height - 300
              )
              .padding(.horizontal, 16)
              .padding(.vertical, 12)
              .scrollContentBackground(.hidden)
              .focused(self.$focusedField, equals: .poemText)
              .bind(self.$store.focusedField, to: self.$focusedField)
              .submitLabel(.done)
          }
          .overlay(
            RoundedRectangle(cornerRadius: 8)
              .stroke(Color.gray.opacity(0.2), lineWidth: 1)
          )
        }
        
        Spacer(minLength: 20)
        
        if self.store.focusedField != .poemText {
          VStack(spacing: 12) {
            Button(action: { self.store.send(.didTapSaveAndStart) }) {
              Text("Save and Start Practicing")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(StihColor.tomato)
                .cornerRadius(8)
            }
            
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
          }
        }
        
        FixedHeightSpacer(self.safeAreaInsets.bottom + 10)
      }
      .padding(.horizontal, 16)
    }
    .ignoresSafeArea()
    .onAppear {
      setupKeyboardObservers()
    }
    .onTapGesture {
      withAnimation {
        fireLogic { self.store.send(.didTapOutsideInput) }
      }
    }
  }
  
  private func setupKeyboardObservers() {
    NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { notification in
      if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
        self.keyboardHeight = keyboardFrame.height
      }
    }
    
    NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
      self.keyboardHeight = 0
    }
  }
}
