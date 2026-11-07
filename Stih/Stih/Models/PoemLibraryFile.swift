//
//  PoemLibraryFile.swift
//  Stih
//

import ComposableArchitecture
import Foundation

struct PoemLibraryFile: Codable {
  static let currentVersion = 1

  let version: Int
  let poems: [PoemRecord]
}

struct PoemRecord: Codable {
  let id: UUID
  let title: String?
  let author: String?
  let poemText: String
  let creationDate: Date

  enum CodingKeys: String, CodingKey {
    case id
    case title
    case author
    case poemText
    case creationDate
  }
}

extension PoemLibraryFile {
  enum DecodingError: Error {
    case unsupportedVersion(Int)
  }

  static func poems(from data: Data) throws -> IdentifiedArrayOf<Poem> {
    let decoder = JSONDecoder()
    let records: [PoemRecord]
    if let file = try? decoder.decode(PoemLibraryFile.self, from: data) {
      guard file.version <= Self.currentVersion else { throw DecodingError.unsupportedVersion(file.version) }
      records = file.poems
    } else {
      records = try decoder.decode([PoemRecord].self, from: data)
    }
    return IdentifiedArray(
      records.compactMap {
        Poem(id: Poem.ID(rawValue: $0.id), title: $0.title, author: $0.author, text: $0.poemText, createdAt: $0.creationDate)
      },
      uniquingIDsWith: { first, _ in first }
    )
  }

  static func poems(from data: Data, storedAt url: URL, now: Date) throws -> IdentifiedArrayOf<Poem> {
    guard !data.isEmpty else { return [] }
    do {
      return try Self.poems(from: data)
    } catch {
      try data.write(to: Self.backupURL(for: url, now: now), options: .withoutOverwriting)
      throw error
    }
  }

  static func data(from poems: IdentifiedArrayOf<Poem>) throws -> Data {
    let file = PoemLibraryFile(
      version: Self.currentVersion,
      poems: poems.map {
        PoemRecord(id: $0.id.rawValue, title: $0.title, author: $0.author, poemText: $0.text, creationDate: $0.createdAt)
      }
    )
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    return try encoder.encode(file)
  }

  static func backupURL(for url: URL, now: Date) -> URL {
    let name = url.deletingPathExtension().lastPathComponent
    let timestamp = Int(now.timeIntervalSince1970)
    return url.deletingLastPathComponent().appending(path: "\(name)-unreadable-\(timestamp).\(url.pathExtension)")
  }
}
