//
//  StudioView.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: StudioFeature.self)
struct StudioView: View {
  @Bindable var store: StoreOf<StudioFeature>
  @FocusState private var focusedField: Field?

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      SheetHeader(
        title: "New poem",
        leading: SheetHeader.Item(title: "Cancel", isEnabled: true, action: { send(.didTapCancel) }),
        trailing: SheetHeader.Item(title: "Save", isEnabled: self.store.canSave, action: { send(.didTapSave) })
      )

      FixedHeightSpacer(Constants.sectionGap)

      self.field(label: "TITLE", text: self.$store.poemTitle, focus: .title)

      FixedHeightSpacer(Constants.sectionGap)

      self.field(label: "AUTHOR", text: self.$store.poemAuthor, focus: .author)

      FixedHeightSpacer(Constants.sectionGap)

      Text("POEM")
        .font(.oswald(.regular, size: Constants.labelSize, relativeTo: .caption))
        .tracking(Constants.labelTracking)
        .accessibilityHidden(true)

      FixedHeightSpacer(Constants.labelToField)

      TextEditor(text: self.$store.poemText)
        .font(.literata(.regular, size: Constants.fieldSize, relativeTo: .body))
        .lineSpacing(Constants.verseLineSpacing)
        .scrollContentBackground(.hidden)
        .padding(Constants.editorInset)
        .background(StihColor.paper)
        .overlay(Rectangle().strokeBorder(StihColor.ink, lineWidth: Constants.borderWidth))
        .focused(self.$focusedField, equals: .poem)
        .accessibilityLabel("Poem")

      if self.store.canStart {
        FixedHeightSpacer(Constants.sectionGap)

        Button("Save and start") { send(.didTapSaveAndStart) }
          .buttonStyle(BlockButtonStyle(kind: .red))
          .disabled(!self.store.canSave)
      }
    }
    .foregroundStyle(StihColor.ink)
    .padding(.horizontal, Constants.screenInset)
    .padding(.bottom, Constants.bottomInset)
    .background(StihColor.cream)
    .interactiveDismissDisabled(self.store.hasDraft)
    .toolbar {
      ToolbarItemGroup(placement: .keyboard) {
        Spacer()
        Button("Done") { self.focusedField = nil }
      }
    }
  }

  private func field(label: String, text: Binding<String>, focus: Field) -> some View {
    VStack(alignment: .leading, spacing: 0) {
      Text(label)
        .font(.oswald(.regular, size: Constants.labelSize, relativeTo: .caption))
        .tracking(Constants.labelTracking)
        .accessibilityHidden(true)

      FixedHeightSpacer(Constants.labelToField)

      TextField("", text: text)
        .font(.literata(.regular, size: Constants.fieldSize, relativeTo: .body))
        .frame(minHeight: Constants.fieldHeight)
        .focused(self.$focusedField, equals: focus)
        .overlay(alignment: .bottom) {
          Rectangle()
            .fill(StihColor.ink)
            .frame(height: Constants.borderWidth)
        }
        .accessibilityLabel(label.capitalized)
    }
  }

  private enum Field {
    case title
    case author
    case poem
  }

  private enum Constants {
    static let screenInset: CGFloat = 20
    static let bottomInset: CGFloat = 12
    static let sectionGap: CGFloat = 18
    static let labelSize: CGFloat = 12
    static let labelTracking: CGFloat = 2
    static let labelToField: CGFloat = 6
    static let fieldSize: CGFloat = 17
    static let fieldHeight: CGFloat = 44
    static let verseLineSpacing: CGFloat = 8
    static let editorInset: CGFloat = 10
    static let borderWidth: CGFloat = 1.5
  }
}
