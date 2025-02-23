//
//  AppDelegate.swift
//  Stih
//
//  Created by Igor Katselenbogen on 14/02/25.
//

import ComposableArchitecture
import UIKit
import SwiftUI

final class AppDelegate: NSObject, UIApplicationDelegate {
  let store = Store(initialState: AppFeature.State()) {
    AppFeature()
  }
  
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    
    self.store.send(.appDelegate(.didFinishLaunching))
    return true
  }
}

@Reducer
public struct AppDelegateFeature {
  public struct State: Equatable {
    public init() {}
  }

  public enum Action: Equatable {
    case didFinishLaunching
  }

  public var body: some ReducerOf<Self> {
    Reduce { _, action in
      switch action {
      case .didFinishLaunching:
        Font.loadCustomFonts()
        return .none
      }
    }
  }
}
