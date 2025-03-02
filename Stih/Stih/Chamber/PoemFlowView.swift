//
//  PoemFlow.swift
//  Stih
//
//  Created by Igor Katselenbogen on 18/01/25.
//

import UIKit
import PinLayout

struct PoemFlowCellModel: Equatable {
  let word: String
  let associatedLinePosition: LinePosition
  let shouldHide: Bool
}

enum LinePosition: Equatable {
  case read
  case current
  case following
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
    self.wordLabel.font = UIFont.poppins(size: 16, weight: .medium)
    self.wordLabel.textColor = .gray
    self.wordLabel.textAlignment = .center
    self.censorView.backgroundColor = UIColor(StihColor.softPeach)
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
    
    switch model.associatedLinePosition {
    case .read:
      self.wordLabel.textColor = UIColor(StihColor.shadowBlack.opacity(0.2))
      self.wordLabel.font = UIFont.poppins(size: 16, weight: .regular)
      
    case .current:
      self.wordLabel.textColor = UIColor(StihColor.shadowBlack)
      self.wordLabel.font = UIFont.poppins(size: 16, weight: .bold)
      
    case .following:
      self.wordLabel.textColor = UIColor(StihColor.shadowBlack.opacity(0.7))
      self.wordLabel.font = UIFont.poppins(size: 16, weight: .regular)
    }
    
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
    let layout = CenteredFlowLayout()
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
    self.collectionView.backgroundColor = UIColor(StihColor.softIvory)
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
          let wordWidth = (word as NSString).size(withAttributes: [.font: UIFont.poppins(size: fontSize, weight: .medium)]).width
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
    
    return minFontSize
  }
  
  private func scrollToCurrentLine() {
    guard let currentIndex = model?.currentLineIndex, currentIndex < collectionView.numberOfSections else { return }
    let indexPath = IndexPath(item: 0, section: currentIndex)
    if !collectionView.indexPathsForVisibleItems.contains(indexPath) {
      collectionView.scrollToItem(at: indexPath, at: .centeredVertically, animated: true)
    }
  }
  
  private func scrollIfNeeded(from oldIndex: Int?, to newIndex: Int) {
    if self.collectionView.contentSize.height <= collectionView.bounds.height {
      return
    }
    guard newIndex != oldIndex else { return }
    
    let targetIndex = max(newIndex - 2, 0)
    if let attributes = self.collectionView.layoutAttributesForItem(at: IndexPath(item: 0, section: targetIndex)) {
      let targetOffsetY = attributes.frame.origin.y
      
      let maxOffsetY = self.collectionView.contentSize.height - self.collectionView.bounds.height
      let adjustedOffsetY = min(targetOffsetY, maxOffsetY)
      
      self.collectionView.setContentOffset(CGPoint(x: 0, y: adjustedOffsetY), animated: true)
    }
  }
}

extension PoemFlowView: UICollectionViewDelegateFlowLayout {
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
    return .zero 
  }
  
  func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    guard let model else { return .zero }
    let word = model.lines[indexPath.section].split(separator: " ")[indexPath.item]
    let font = UIFont.poppins(size: 16, weight: .medium)
    let size = (word as NSString).size(withAttributes: [.font: font])
    
    let proportionalMargin = size.width / 10
    return CGSize(width: size.width + proportionalMargin, height: size.height + 8)
  }
  
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    self.didTapLine?(indexPath.section)
  }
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
    
    var associatedLinePosition: LinePosition {
      guard indexPath.section != model.currentLineIndex else { return .current }
      return indexPath.section < model.currentLineIndex ? .read : .following
    }
    
    cell.model = .init(
      word: String(word),
      associatedLinePosition: associatedLinePosition,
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
