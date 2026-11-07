import SwiftUI
import Testing
import UIKit

@testable import Stih

@Suite
struct FontTests {
  @Test(arguments: Font.Oswald.allCases.map(\.rawValue) + Font.Literata.allCases.map(\.rawValue))
  func `every brand face is bundled and registered under its PostScript name`(name: String) {
    // when
    let font = UIFont(name: name, size: 17)

    // then
    #expect(font?.fontName == name)
  }
}
