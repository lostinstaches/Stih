// Copyright © KRNL. All rights reserved.

import Foundation

/// Executes a closure and optionally returns a value.
/// This utility function simplifies the use of closures, especially in UI code, by eliminating the need to explicitly handle return values with the `_ =` prefix.
///
///  Usage:
///
/// - **UI Animation**: Execute logic within a SwiftUI animation block.
///   ```swift
///   withAnimation(.easeOut(duration: 0.5)) {
///       fireLogic { self.store.send(.didTapBack) }
///   }
///   ```
/// - **Conditional Execution**: Run a block of code only under certain conditions without dealing with its return value.
///   ```swift
///   if isUserLoggedIn {
///       fireLogic { self.updateUserInterface() }
///   }
///   ```
@discardableResult
public func fireLogic(closure: () -> Any?) -> Any? {
  return closure()
}
