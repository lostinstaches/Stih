//
//  CenteredFlowLayout.swift
//  Stih
//
//  Created by Igor Katselenbogen on 02/03/25.
//

import UIKit

class CenteredFlowLayout: UICollectionViewFlowLayout {
  private let wrappedLineSpacing: CGFloat = 2
  
  override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
    guard let attributes = super.layoutAttributesForElements(in: rect)?.map({ $0.copy() }) as? [UICollectionViewLayoutAttributes] else { return nil }
    
    var lineGroups: [CGFloat: [UICollectionViewLayoutAttributes]] = [:]
    var lastY: CGFloat = -1
    
    // First pass: Group by Y position
    attributes.forEach { attribute in
      if attribute.frame.minY != lastY {
        lastY = attribute.frame.minY
      }
      lineGroups[lastY, default: []].append(attribute)
    }
    
    let sortedYPositions = lineGroups.keys.sorted()
    
    // Second pass: Center each line
    for (index, yPosition) in sortedYPositions.enumerated() {
      let lineAttributes = lineGroups[yPosition]!.sorted { $0.indexPath.item < $1.indexPath.item }
      
      let totalWidth = lineAttributes.reduce(0) { $0 + $1.frame.width }
      let totalSpacing = CGFloat(lineAttributes.count - 1) * minimumInteritemSpacing
      let totalRowWidth = totalWidth + totalSpacing
      
      guard let collectionView = collectionView else { continue }
      
      // Calculate the starting X position to center the line
      let startX = (collectionView.frame.width - totalRowWidth) / 2
      var xOffset = startX
      
      // Position each attribute
      for attribute in lineAttributes {
        attribute.frame.origin.x = xOffset
        xOffset += attribute.frame.width + minimumInteritemSpacing
        
        // Handle wrapped lines
        if index > 0 {
          let previousLineAttributes = lineGroups[sortedYPositions[index - 1]]!
          if !previousLineAttributes.isEmpty && previousLineAttributes[0].indexPath.section == attribute.indexPath.section {
            let previousY = previousLineAttributes[0].frame.maxY
            attribute.frame.origin.y = previousY + wrappedLineSpacing
          }
        }
      }
    }
    
    return attributes
  }
  
  override func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
    return true
  }
}
