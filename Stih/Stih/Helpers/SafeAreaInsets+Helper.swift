//
//  SafeAreaInsets+Helper.swift
//  Stih
//
//  Created by Igor Katselenbogen on 30/12/24.
//

import SwiftUI

extension EnvironmentValues {
  public var safeAreaInsets: EdgeInsets {
    self[SafeAreaInsetsKey.self]
  }
}

private struct SafeAreaInsetsKey: EnvironmentKey {
  static var defaultValue: EdgeInsets {
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let safeAreaInsets = windowScene.windows.first?.safeAreaInsets.swiftUiInsets
    else { return EdgeInsets() }
    return safeAreaInsets
  }
}

extension UIEdgeInsets {
  fileprivate var swiftUiInsets: EdgeInsets {
    EdgeInsets(top: top, leading: left, bottom: bottom, trailing: right)
  }
}
