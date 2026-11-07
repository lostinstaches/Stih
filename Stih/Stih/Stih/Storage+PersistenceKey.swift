//
//  Storage+PersistenceKey.swift
//  Stih
//
//  Created by Igor Katselenbogen on 12/01/25.
//

import ComposableArchitecture
import Foundation

extension SharedKey where Self == FileStorageKey<IdentifiedArrayOf<Poem>>.Default {
  public static var poems: Self {
    Self[.fileStorage(.documentsDirectory.appending(path: "poems.json")), default: []]
  }
}
