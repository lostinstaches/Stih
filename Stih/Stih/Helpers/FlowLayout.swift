//
//  FlowLayout.swift
//  Stih
//

import SwiftUI

struct FlowLayout: Layout {
  let spacing: CGFloat
  let lineSpacing: CGFloat

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
    let rows = self.rows(for: subviews, width: proposal.width ?? .infinity)
    let width = rows.map(\.width).max() ?? 0
    let height = rows.map(\.height).reduce(0, +) + self.lineSpacing * CGFloat(max(rows.count - 1, 0))
    return CGSize(width: width, height: height)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
    var y = bounds.minY
    for row in self.rows(for: subviews, width: bounds.width) {
      var x = bounds.minX
      for index in row.indices {
        let size = subviews[index].sizeThatFits(.unspecified)
        subviews[index].place(at: CGPoint(x: x, y: y + row.height - size.height), proposal: ProposedViewSize(size))
        x += size.width + self.spacing
      }
      y += row.height + self.lineSpacing
    }
  }

  func explicitAlignment(
    of guide: VerticalAlignment,
    in bounds: CGRect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout Void
  ) -> CGFloat? {
    guard guide == .firstTextBaseline, let row = self.rows(for: subviews, width: bounds.width).first, let index = row.indices.first else {
      return nil
    }
    let dimensions = subviews[index].dimensions(in: .unspecified)
    return bounds.minY + row.height - dimensions.height + dimensions[.firstTextBaseline]
  }

  private func rows(for subviews: Subviews, width: CGFloat) -> [Row] {
    var rows: [Row] = []
    var current = Row(indices: [], width: 0, height: 0)
    for index in subviews.indices {
      let size = subviews[index].sizeThatFits(.unspecified)
      let proposedWidth = current.indices.isEmpty ? size.width : current.width + self.spacing + size.width
      if proposedWidth > width, !current.indices.isEmpty {
        rows.append(current)
        current = Row(indices: [index], width: size.width, height: size.height)
      } else {
        current = Row(indices: current.indices + [index], width: proposedWidth, height: max(current.height, size.height))
      }
    }
    if !current.indices.isEmpty {
      rows.append(current)
    }
    return rows
  }

  private struct Row {
    let indices: [Int]
    let width: CGFloat
    let height: CGFloat
  }
}
