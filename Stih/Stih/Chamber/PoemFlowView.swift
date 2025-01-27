//
//  PoemFlow.swift
//  Stih
//
//  Created by Igor Katselenbogen on 18/01/25.
//

import UIKit
import PinLayout

// TODO:
// 2. Bring back autoscroll
// 3. Bring back single computation of things.

// Secondary TODO:
// 1. Would be nice to actually pass an array of arrays instead of splitting words every time.
// 2. Break in different files
// 3. Maybe add modes (severly blind, a bit blind, open completely)

struct PoemFlowCellModel: Equatable {
  let word: String
  let isHighlighted: Bool
  let shouldHide: Bool
//  let fontSize: CGFloat
}

class PoemFlowCell: UICollectionViewCell {
  static let reuseIdentifier = "PoemFlowCell"
  let wordLabel = UILabel()
  let censorView = UIView()
  
  var model: PoemFlowCellModel? {
    didSet {
      self.update(oldModel: oldValue)
    }
  }
  
  override init(frame: CGRect) {
    super.init(frame: frame)
    self.setup()
    self.style()
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  private func setup() {
    self.contentView.addSubview(self.wordLabel)
    self.contentView.addSubview(self.censorView)
    
    self.wordLabel.translatesAutoresizingMaskIntoConstraints = false
    self.censorView.translatesAutoresizingMaskIntoConstraints = false
  }
  
  private func style() {
    self.wordLabel.font = UIFont.systemFont(ofSize: 18)
    self.wordLabel.textColor = .gray
    self.wordLabel.textAlignment = .center
    self.censorView.backgroundColor = .black.withAlphaComponent(0.9)
    self.contentView.layer.cornerRadius = 4
  }
  
  override func layoutSubviews() {
    super.layoutSubviews()
    
    self.wordLabel.pin
      .all()
      .sizeToFit(.width)
    
    self.censorView.pin
      .center(to: self.wordLabel.anchor.center)
      .width(self.wordLabel.bounds.width)
      .height(self.wordLabel.bounds.height)
  }
  
  func update(oldModel: PoemFlowCellModel?) {
    guard let model = self.model, model != oldModel else { return }
    
    self.wordLabel.text = model.word
    self.wordLabel.textColor = model.isHighlighted ? .black : .gray
    self.wordLabel.font =  model.isHighlighted
    ? UIFont.boldSystemFont(ofSize: 18)
    : UIFont.systemFont(ofSize: 18)
    self.wordLabel.backgroundColor = model.isHighlighted ? UIColor(StihColor.tomato).withAlphaComponent(0.4) : .clear
    
    self.censorView.isHidden = !model.shouldHide
  }
}

// MARK: - Main PoemFlowView
class PoemFlowView: UIView {
  private var collectionView: UICollectionView!
  var didTapLine: ((Int) -> Void)?
  
  var model: PoemFlowVM? {
    didSet {
      self.update(oldModel: oldValue)
    }
  }
  
  override init(frame: CGRect) {
    super.init(frame: frame)
    self.setup()
    self.style()
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  private func setup() {
    let layout = UICollectionViewFlowLayout()
    layout.minimumLineSpacing = 8
    layout.minimumInteritemSpacing = 4
    
    self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    self.collectionView.translatesAutoresizingMaskIntoConstraints = false
    
    self.collectionView.dataSource = self
    self.collectionView.delegate = self
    self.collectionView.register(PoemFlowCell.self, forCellWithReuseIdentifier: PoemFlowCell.reuseIdentifier)
    
    self.addSubview(self.collectionView)
  }
  
  private func style() {
    self.collectionView.backgroundColor = .white
  }
  
  override func layoutSubviews() {
    super.layoutSubviews()
    self.collectionView.pin.all()
  }
  
  func update(oldModel: PoemFlowVM?) {
    guard let model = self.model, model != oldModel else { return }
    
    if model.currentLineIndex != oldModel?.currentLineIndex {
      self.scrollToCurrentLine()
      self.scrollIfNeeded(from: oldModel?.currentLineIndex, to: model.currentLineIndex)
    }
    
//    if model.lines != oldModel?.lines {
//      cachedFontSize = nil
//    }

    self.collectionView.reloadData()
  }
  
  private func calculateOptimalFontSize() -> CGFloat {
    guard let model else { return 18 }
    
    let maxWidth = collectionView.bounds.width - 32
    let maxFontSize: CGFloat = 22
    let minFontSize: CGFloat = 10
    
    for fontSize in stride(from: maxFontSize, through: minFontSize, by: -1) {
      let fitsAll = model.lines.allSatisfy { line in
        let words = line.split(separator: " ")
        let totalWordsWidth = words.reduce(0) { sum, word in
          // Add 10% margin for each word
          let wordWidth = (word as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: fontSize)]).width
          return sum + wordWidth + (wordWidth / 10)
        }
        // Add spacing between words
        let spacingWidth = CGFloat(words.count - 1) * 4 // minimumInteritemSpacing
        return (totalWordsWidth + spacingWidth) <= maxWidth
      }
      
      if fitsAll {
        return fontSize
      }
    }
    
    print("POC - min font size", minFontSize)
    return minFontSize
  }
  
//  private var cachedFontSize: CGFloat?
//
//  private func optimalFontSize(for word: String) -> CGFloat {
//    if cachedFontSize == nil {
//      cachedFontSize = calculateOptimalFontSize()
//    }
//    return cachedFontSize ?? 18
//  }
//  
  private func scrollToCurrentLine() {
    guard let currentIndex = model?.currentLineIndex, currentIndex < collectionView.numberOfSections else { return }
    let indexPath = IndexPath(item: 0, section: currentIndex)
    if !collectionView.indexPathsForVisibleItems.contains(indexPath) {
      collectionView.scrollToItem(at: indexPath, at: .centeredVertically, animated: true)
    }
  }
  
  private func scrollIfNeeded(from oldIndex: Int?, to newIndex: Int) {
    // TODO: If it is smaller than the whole bounds, nothing to be done..!!
    
    if self.collectionView.contentSize.height <= collectionView.bounds.height {
      return
    }
    
    guard newIndex > 2, newIndex != oldIndex else { return }
    let targetIndex = max(newIndex - 2, 0)
    
    
    
    var offsetY: CGFloat = 0
    for section in 0...targetIndex {
      if let attributes = self.collectionView.layoutAttributesForItem(at: IndexPath(item: 0, section: section)) {
        let sectionHeight = attributes.frame.height
        offsetY += sectionHeight + ((self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout)?.minimumLineSpacing ?? 0)
      }
    }
    
    
    let maxOffsetY = self.collectionView.contentSize.height - self.collectionView.bounds.height
    let adjustedOffsetY = min(offsetY, maxOffsetY)
    self.collectionView.setContentOffset(CGPoint(x: 0, y: adjustedOffsetY), animated: true)
  }
}

extension PoemFlowView: UICollectionViewDelegateFlowLayout {
  
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return .zero  // This ensures no additional section insets
    }
  
  
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    guard let model else { return .zero }
    let word = model.lines[indexPath.section].split(separator: " ")[indexPath.item]
//    self.calculateOptimalFontSize()
    let font = UIFont.systemFont(ofSize: 18)
    let size = (word as NSString).size(withAttributes: [.font: font])
    
    let proportionalMargin = size.width / 10
    return CGSize(width: size.width + proportionalMargin, height: size.height + 8)
  }
  
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    self.didTapLine?(indexPath.section)
  }
  
//  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
//          return 4
//      }
//      
//      func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
//          return 8
//      }
}

extension PoemFlowView: UICollectionViewDataSource {
  func numberOfSections(in collectionView: UICollectionView) -> Int {
    guard let model else { return 0 }
    return model.lines.count
  }
  
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    guard let model else { return 0 }
    return model.lines[section].split(separator: " ").count
  }
  
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    guard let model,
          let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PoemFlowCell.reuseIdentifier, for: indexPath) as? PoemFlowCell
    else { return UICollectionViewCell() }
          
    let word = model.lines[indexPath.section].split(separator: " ")[indexPath.item]
    
    cell.model = .init(
      word: String(word),
      isHighlighted: indexPath.section == model.currentLineIndex,
      shouldHide: model.shouldHideSomeWords && model.potentialIndexesToHide.contains(indexPath.item)
    )
    return cell
  }
}

// MARK: - View Model
struct PoemFlowVM: Equatable {
  let lines: [String]
  let currentLineIndex: Int
  let shouldHideSomeWords: Bool
  let potentialIndexesToHide: Set<Int>
}

// MARK: - String Extension
extension String {
  func width(withConstrainedHeight height: CGFloat, font: UIFont) -> CGFloat {
    let constraintRect = CGSize(width: .greatestFiniteMagnitude, height: height)
    let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [.font: font], context: nil)
    return ceil(boundingBox.width)
  }
}
