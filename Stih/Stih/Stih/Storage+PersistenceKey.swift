//
//  Storage+PersistenceKey.swift
//  Stih
//
//  Created by Igor Katselenbogen on 12/01/25.
//

import ComposableArchitecture
import Foundation

extension PersistenceKey where Self == PersistenceKeyDefault<FileStorageKey<IdentifiedArrayOf<Poem>>> {
  public static var poems: Self {
    PersistenceKeyDefault(.fileStorage(.documentsDirectory.appending(path: "poems.json")), [])
  }
}
