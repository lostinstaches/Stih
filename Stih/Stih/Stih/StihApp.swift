//
//  StihApp.swift
//  Stih
//
//  Created by Igor Katselenbogen on 29/12/24.
//

import SwiftUI

@main
struct StihApp: App {
  @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
  
  var body: some Scene {
    WindowGroup {
      AppFlowView(store: self.appDelegate.store)
      .preferredColorScheme(.dark)
    }
  }
}
