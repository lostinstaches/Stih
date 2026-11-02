//
//  Poem.swift
//  Stih
//
//  Created by Igor Katselenbogen on 30/12/24.
//

import Foundation

public struct Poem: Equatable, Identifiable, Codable {
  public var id: String
  let title: String?
  let author: String?
  let poemText: String
  let creationDate: Date
  
  init(title: String?, author: String?, poemText: String) {
    self.id = UUID().uuidString
    self.title = title
    self.poemText = poemText
    self.author = author
    self.creationDate = Date()
  }
}

extension Array where Element == Poem {
  public static var mock: Self {
    [
      .init(
        title: "К Чаадаеву",
        author: "Alexander Pushkin",
        poemText: """
                  Любви, надежды, тихой славы
                  Недолго нежил нас обман,
                  Исчезли юные забавы,
                  Как сон, как утренний туман;
                  Но в нас горит еще желанье,
                  Под гнетом власти роковой
                  Нетерпеливою душой
                  Отчизны внемлем призыванье.
                  Мы ждем с томленьем упованья
                  Минуты вольности святой,
                  Как ждет любовник молодой
                  Минуты верного свиданья.
                  Пока свободою горим,
                  Пока сердца для чести живы,
                  Мой друг, отчизне посвятим
                  Души прекрасные порывы!
                  Товарищ, верь: взойдет она,
                  Звезда пленительного счастья,
                  Россия вспрянет ото сна,
                  И на обломках самовластья
                  Напишут наши имена!
                  """
      )
    ]
  }
}

