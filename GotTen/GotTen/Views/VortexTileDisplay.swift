import UIKit
import SnapKit

class VortexTileDisplay: UIView {
    private let imageDisplay = UIImageView()
    private let hiddenState: Bool
    private let tile: VortexTile?
    
    var tapHandler: (() -> Void)?
    
    init(tile: VortexTile?, hiddenState: Bool = false) {
        self.tile = tile
        self.hiddenState = hiddenState
        super.init(frame: .zero)
        configureDisplay()
    }
    
    required init?(coder: NSCoder) {
        self.tile = nil
        self.hiddenState = false
        super.init(coder: coder)
        configureDisplay()
    }
    
    private func configureDisplay() {
        backgroundColor = .clear
        
        imageDisplay.contentMode = .scaleAspectFit
        imageDisplay.clipsToBounds = true
        addSubview(imageDisplay)
        imageDisplay.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        if hiddenState {
            imageDisplay.image = UIImage(named: "cover")
        } else if let currentTile = tile {
            imageDisplay.image = UIImage(named: currentTile.name)
        }
        
        layer.cornerRadius = 8
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 4
        layer.shadowOpacity = 0.3
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        addGestureRecognizer(tapRecognizer)
        isUserInteractionEnabled = true
    }
    
    @objc private func handleTap() {
        tapHandler?()
    }
    
    func refreshTile(_ newTile: VortexTile?, hidden: Bool) {
        if hidden {
            imageDisplay.image = UIImage(named: "cover")
        } else if let tileToShow = newTile {
            imageDisplay.image = UIImage(named: tileToShow.name)
        }
    }
    
    func toggleInteraction(_ enabled: Bool) {
        isUserInteractionEnabled = enabled
        alpha = enabled ? 1.0 : 0.5
    }
}

