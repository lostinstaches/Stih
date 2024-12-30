//
//  FixedHeightSpacer.swift
//  Stih
//
//  Created by Igor Katselenbogen on 21/12/24.
//

import SwiftUI

/// Simple reusable component that adds fixed vertical spacing between 2 other ui components.
///
/// Use case would be if there is fixed space needed between components:
/// ```
/// var body: some View {
///     topView()
///     bottomView()
/// }
/// ```
/// one option is to add `.padding` to any of them:
/// ```
/// var body: some View {
///     topView()
///         .padding(.bottom, 16)
///     bottomView()
/// }
/// ```
/// but if rearrangement is needed, then the padding is no longer valid.
/// Using this new spacer, it's easy to compose the layout:
/// ```
/// var body: some View {
///     topView()
///     FixedHeightSpacer(height: 16)
///     bottomView()
/// }
/// ```
public struct FixedHeightSpacer: View {
  let height: CGFloat

  public init(_ height: CGFloat) {
    self.height = height
  }

  public var body: some View {
    Spacer().frame(height: self.height)
  }
}
