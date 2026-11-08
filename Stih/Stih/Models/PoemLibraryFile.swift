//
//  PoemLibraryFile.swift
//  Stih
//

import ComposableArchitecture
import Foundation

struct PoemLibraryFile: Codable {
  static let currentVersion = 2

  let version: Int
  let poems: [PoemRecord]
}

struct PoemRecord: Codable {
  let id: UUID
  let title: String?
  let author: String?
  let poemText: String
  let creationDate: Date
  let progress: ProgressRecord?
}

struct ProgressRecord: Codable {
  let mastery: Int
  let level: Int
  let due: Int
  let lastRevisit: Int?
  let lastRevisitWasDue: Bool?
  let misses: [MissRecord]
}

struct MissRecord: Codable {
  let line: Int
  let index: Int
  let count: Double
}

extension PoemLibraryFile {
  enum DecodingError: Error {
    case unsupportedVersion(Int)
    case invalidProgress(UUID)
  }

  static func poems(from data: Data, today: Day) throws -> IdentifiedArrayOf<Poem> {
    let decoder = JSONDecoder()
    let version: Int
    let records: [PoemRecord]
    if let file = try? decoder.decode(PoemLibraryFile.self, from: data) {
      guard file.version <= Self.currentVersion else { throw DecodingError.unsupportedVersion(file.version) }
      version = file.version
      records = file.poems
    } else {
      version = 1
      records = try decoder.decode([PoemRecord].self, from: data)
    }
    let poems = try records.compactMap { record in
      Poem(
        id: Poem.ID(rawValue: record.id),
        title: record.title,
        author: record.author,
        text: record.poemText,
        createdAt: record.creationDate,
        progress: try version == 1 ? .new(due: today) : Self.progress(from: record)
      )
    }
    return IdentifiedArray(poems, uniquingIDsWith: { first, _ in first })
  }

  static func poems(from data: Data, storedAt url: URL, today: Day, now: Date) throws -> IdentifiedArrayOf<Poem> {
    guard !data.isEmpty else { return [] }
    do {
      return try Self.poems(from: data, today: today)
    } catch {
      try data.write(to: Self.backupURL(for: url, now: now), options: .withoutOverwriting)
      throw error
    }
  }

  static func data(from poems: IdentifiedArrayOf<Poem>) throws -> Data {
    let file = PoemLibraryFile(
      version: Self.currentVersion,
      poems: poems.map {
        PoemRecord(
          id: $0.id.rawValue,
          title: $0.title,
          author: $0.author,
          poemText: $0.text,
          creationDate: $0.createdAt,
          progress: ProgressRecord(
            mastery: $0.progress.mastery.rawValue,
            level: $0.progress.level.rawValue,
            due: $0.progress.due.rawValue,
            lastRevisit: $0.progress.lastRevisit?.day.rawValue,
            lastRevisitWasDue: $0.progress.lastRevisit?.wasDue,
            misses: $0.progress.misses
              .sorted { ($0.key.line, $0.key.index) < ($1.key.line, $1.key.index) }
              .map { MissRecord(line: $0.key.line, index: $0.key.index, count: $0.value) }
          )
        )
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

  private static func progress(from record: PoemRecord) throws -> Poem.Progress {
    guard
      let progress = record.progress,
      let mastery = Mastery(rawValue: progress.mastery),
      let level = HidingLevel(rawValue: progress.level)
    else { throw DecodingError.invalidProgress(record.id) }
    return Poem.Progress(
      mastery: mastery,
      level: level,
      due: Day(rawValue: progress.due),
      lastRevisit: progress.lastRevisit.map { Poem.Progress.Revisit(day: Day(rawValue: $0), wasDue: progress.lastRevisitWasDue ?? true) },
      misses: Dictionary(
        progress.misses.map { (Poem.Word.ID(line: $0.line, index: $0.index), $0.count) },
        uniquingKeysWith: { first, _ in first }
      )
    )
  }
}
