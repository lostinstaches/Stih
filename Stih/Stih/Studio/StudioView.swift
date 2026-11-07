//
//  StudioView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

struct StudioView: View {
  @Bindable var store: StoreOf<StudioFeature>
  @Environment(\.safeAreaInsets) private var safeAreaInsets
  @FocusState var focusedField: StudioFeature.State.Field?
  @State private var keyboardHeight: CGFloat = 0
  
  init(store: StoreOf<StudioFeature>) {
    self.store = store
  }
  
  var body: some View {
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
          
          Text("POEM STUDIO")
            .font(.poppins(size: 16, weight: .medium))
            .foregroundColor(StihColor.shadowBlack).opacity(0.3)
        }
        
        FixedHeightSpacer(20)
        VStack(alignment: .leading, spacing: 16) {
          
          if self.store.focusedField != .poemText {
            ZStack(alignment: .leading) {
              if self.store.poemTitle.isEmpty && self.store.focusedField != .poemTitle {
                Text("Enter poem title...")
                  .font(.poppins(size: 14, weight: .regular))
                  .foregroundColor(StihColor.shadowBlack.opacity(0.4))
                  .padding(.all, 16)
              }
              
              TextField("", text: self.$store.poemTitle)
                .font(.poppins(size: 14, weight: .regular))
                .foregroundColor(StihColor.shadowBlack)
                .padding(16)
                .background(Color.clear)
                .focused(self.$focusedField, equals: .poemTitle)
                .bind(self.$store.focusedField, to: self.$focusedField)
                .submitLabel(.done)
                .overlay(
                  RoundedRectangle(cornerRadius: 4)
                    .stroke(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                )
            }
            
            ZStack(alignment: .leading) {
              if self.store.poemAuthor.isEmpty && self.store.focusedField != .poemAuthor {
                Text("Author...")
                  .font(.poppins(size: 14, weight: .regular))
                  .foregroundColor(StihColor.shadowBlack.opacity(0.4))
                  .padding(.all, 16)
              }
              
              TextField("", text: self.$store.poemAuthor)
                .font(.poppins(size: 14, weight: .regular))
                .foregroundColor(StihColor.shadowBlack)
                .padding(16)
                .background(Color.clear)
                .focused(self.$focusedField, equals: .poemAuthor)
                .bind(self.$store.focusedField, to: self.$focusedField)
                .submitLabel(.done)
                .overlay(
                  RoundedRectangle(cornerRadius: 4)
                    .stroke(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
                )
            }
          }
          
          ZStack(alignment: .topLeading) {
            if self.store.poemText.isEmpty && self.store.focusedField != .poemText {
              Text("Paste here your poem text...")
                .font(.poppins(size: 14, weight: .regular))
                .foregroundColor(StihColor.shadowBlack.opacity(0.4))
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            
            StihTextEditor(
              text: self.$store.poemText,
              isFocused: Binding(
                get: { self.store.focusedField == .poemText },
                set: { if $0 { self.store.focusedField = .poemText } else { self.store.focusedField = nil } }
              ),
              font: .poppins(size: 14, weight: .regular),
              textColor: UIColor(StihColor.shadowBlack)
            )
            .frame(
              maxHeight: self.store.focusedField == .poemText ?
              UIScreen.main.bounds.height - keyboardHeight - safeAreaInsets.top - 150 :
                UIScreen.main.bounds.height - 300
            )
          }
          .overlay(
            RoundedRectangle(cornerRadius: 4)
              .stroke(StihColor.shadowBlack.opacity(0.2), lineWidth: 1)
          )
        }
        
        Spacer(minLength: 20)
        
        if self.store.focusedField != .poemText {
          VStack(spacing: 12) {
            Button(action: { self.store.send(.didTapSaveAndStart) }) {
              Text("Save and Start Practicing")
                .font(.poppins(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(StihColor.tomato)
                .cornerRadius(10)
            }
            .disabled(!self.store.canSave)
            
            Button(action: { self.store.send(.didTapSaveAndReturn) }) {
              Text("Save and Return")
                .font(.poppins(size: 16, weight: .medium))
                .foregroundColor(StihColor.shadowBlack)
                .frame(maxWidth: .infinity)
                .padding()
                .background(.clear)
                .cornerRadius(10)
                .overlay(
                  RoundedRectangle(cornerRadius: 10)
                    .stroke(StihColor.shadowBlack, lineWidth: 1)
                )
            }
            .disabled(!self.store.canSave)
          }
          .opacity(self.store.canSave ? 1 : 0.4)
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

struct StihTextEditor: UIViewRepresentable {
  @Binding var text: String
  @Binding var isFocused: Bool
  let font: UIFont
  let textColor: UIColor
  
  func makeUIView(context: Context) -> UITextView {
    let textView = UITextView()
    textView.delegate = context.coordinator
    textView.font = font
    textView.textColor = textColor
    textView.backgroundColor = .clear
    textView.textContainerInset = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
    textView.isScrollEnabled = true
    textView.alwaysBounceVertical = true
    
    let toolbar = UIToolbar()
    toolbar.sizeToFit()
    let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
    let doneButton = UIBarButtonItem(title: "Done", style: .done, target: context.coordinator, action: #selector(Coordinator.doneButtonTapped))
    toolbar.items = [flexSpace, doneButton]
    textView.inputAccessoryView = toolbar
    
    return textView
  }
  
  func updateUIView(_ uiView: UITextView, context: Context) {
    if uiView.text != self.text {
      uiView.text = self.text
    }
    
    if self.isFocused && !uiView.isFirstResponder {
      uiView.becomeFirstResponder()
    } else if !self.isFocused && uiView.isFirstResponder {
      uiView.resignFirstResponder()
    }
    
    if uiView.isFirstResponder {
      uiView.scrollRangeToVisible(uiView.selectedRange)
    }
  }
  
  func makeCoordinator() -> Coordinator {
    Coordinator(self)
  }
  
  class Coordinator: NSObject, UITextViewDelegate {
    var parent: StihTextEditor
    
    init(_ parent: StihTextEditor) {
      self.parent = parent
    }
    
    func textViewDidChange(_ textView: UITextView) {
      parent.text = textView.text
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
      parent.isFocused = true
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
      parent.isFocused = false
    }
    
    @objc func doneButtonTapped() {
      parent.isFocused = false
    }
  }
}
