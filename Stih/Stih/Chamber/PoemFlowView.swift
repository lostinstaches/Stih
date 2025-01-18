//
//  PoemFlow.swift
//  Stih
//
//  Created by Igor Katselenbogen on 18/01/25.
//

import UIKit

class PoemFlowView: UIView {
  private let scrollView: UIScrollView = UIScrollView()
  private let stackView: UIStackView = UIStackView()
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
    scrollView.showsVerticalScrollIndicator = false
    addSubview(scrollView)
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    
    stackView.axis = .vertical
    stackView.spacing = 12
    scrollView.addSubview(stackView)
    stackView.translatesAutoresizingMaskIntoConstraints = false
    self.layoutSubviews()
  }
  
  private func style() {
    backgroundColor = .white
  }
  
  override func layoutSubviews() {
    super.layoutSubviews()
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: bottomAnchor)
    ])
    
    NSLayoutConstraint.activate([
      stackView.topAnchor.constraint(equalTo: scrollView.topAnchor),
      stackView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
      stackView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
      stackView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
      stackView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
    ])
    
    self.scrollToCurrentLine(animated: false)
  }
  
  func update(oldModel: PoemFlowVM?) {
    guard let model = self.model, model != oldModel else { return }
    if model.lines != oldModel?.lines {
      self.updateLines(with: model.lines)
    }
    self.scrollToCurrentLine(animated: true)
    
    if model.currentLineIndex != oldModel?.currentLineIndex {
      self.highlightCurrentLine(index: model.currentLineIndex)
      self.scrollIfNeeded(from: oldModel?.currentLineIndex, to: model.currentLineIndex)
    }
  }
  
  private func updateLines(with lines: [String]) {
    self.stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    
    let maxWidth = UIScreen.main.bounds.width - (16 * 2)
    let maxFontSize: CGFloat = 22
    let minFontSize: CGFloat = 10
    var optimalFontSize = maxFontSize
    
    for fontSize in stride(from: maxFontSize, through: minFontSize, by: -1) {
      
      let fitsAll = lines.allSatisfy { line in
        let textWidth = line.width(withConstrainedHeight: 24, font: UIFont.systemFont(ofSize: fontSize))
        return textWidth <= maxWidth
      }
      if fitsAll {
        optimalFontSize = fontSize
        break
      }
    }
    
    for (index, line) in lines.enumerated() {
      let label = UILabel()
      label.text = line
      label.font = UIFont.systemFont(ofSize: optimalFontSize)
      label.textColor = .gray
      label.numberOfLines = 1
      label.lineBreakMode = .byWordWrapping
      label.isUserInteractionEnabled = true
      label.tag = index
      let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapLine(_:)))
      label.addGestureRecognizer(tapGesture)
      self.stackView.addArrangedSubview(label)
    }
  }
  
  private func highlightCurrentLine(index: Int) {
    for (idx, view) in stackView.arrangedSubviews.enumerated() {
      guard let label = view as? UILabel else { continue }
      label.font = idx == index ? UIFont.boldSystemFont(ofSize: label.font.pointSize) : UIFont.systemFont(ofSize: label.font.pointSize)
      label.textColor = idx == index ? .black : .gray
    }
    scrollToCurrentLine(animated: true)
  }
  
  private func scrollToCurrentLine(animated: Bool) {
    guard let index = model?.currentLineIndex, index < stackView.arrangedSubviews.count else { return }
    let targetLabel = stackView.arrangedSubviews[index]
    scrollView.scrollRectToVisible(targetLabel.frame, animated: animated)
  }
  
  private func scrollIfNeeded(from oldIndex: Int?, to newIndex: Int) {
        guard newIndex > 2, newIndex != oldIndex else { return }
        let targetIndex = max(newIndex - 2, 0)
        let offsetY = stackView.arrangedSubviews[0...targetIndex].reduce(0) { $0 + $1.frame.height + stackView.spacing }
        
        let maxOffsetY = scrollView.contentSize.height - scrollView.bounds.height
        let adjustedOffsetY = min(offsetY, maxOffsetY)
        
        scrollView.setContentOffset(CGPoint(x: 0, y: adjustedOffsetY), animated: true)
    }
  @objc private func didTapLine(_ sender: UITapGestureRecognizer) {
    guard let index = sender.view?.tag else { return }
    self.didTapLine?(index)
  }
}

extension String {
  func width(withConstrainedHeight height: CGFloat, font: UIFont) -> CGFloat {
    let constraintRect = CGSize(width: .greatestFiniteMagnitude, height: height)
    let attributes: [NSAttributedString.Key: Any] = [.font: font]
    
    let boundingBox = self.boundingRect(
      with: constraintRect,
      options: [.usesLineFragmentOrigin, .usesFontLeading, .usesDeviceMetrics],
      attributes: attributes,
      context: nil
    )
    
    return max(ceil(boundingBox.width), 0)  // Ensure non-negative width
  }
}

// MARK: - View Model

struct PoemFlowVM: Equatable {
  let lines: [String]
  let currentLineIndex: Int
}
