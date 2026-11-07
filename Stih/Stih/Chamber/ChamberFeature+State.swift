//
//  ChamberFeature+State.swift
//  Stih
//

import Foundation

extension ChamberFeature.State {
  enum Playback: Equatable {
    case paused
    case playing
  }

  struct LineCursor: Equatable {
    private(set) var index: Int
    private let lastIndex: Int

    init(lineCount: Int) {
      self.index = 0
      self.lastIndex = lineCount - 1
    }

    var isAtEnd: Bool {
      self.index == self.lastIndex
    }

    mutating func move(to index: Int) {
      self.index = min(max(index, 0), self.lastIndex)
    }
  }
}
