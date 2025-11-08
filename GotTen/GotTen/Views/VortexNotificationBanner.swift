import UIKit
import SnapKit

class VortexNotificationBanner: UIView {
    private let textLabel = UILabel()
    private var autoHideTimer: Timer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configureBanner()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureBanner()
    }
    
    private func configureBanner() {
        backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 0.95)
        layer.cornerRadius = 12
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.4
        
        textLabel.font = UIFont.boldSystemFont(ofSize: 20)
        textLabel.textColor = .white
        textLabel.textAlignment = .center
        textLabel.numberOfLines = 0
        addSubview(textLabel)
        
        textLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }
    }
    
    func setupMessage(_ message: String, forHuman: Bool) {
        textLabel.text = message
        
        if forHuman {
            backgroundColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 0.95)
        } else {
            backgroundColor = UIColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 0.95)
        }
    }
    
    func present(in view: UIView, duration: TimeInterval = 2.0) {
        view.subviews.forEach { subview in
            if subview is VortexNotificationBanner {
                subview.removeFromSuperview()
            }
        }
        
        view.addSubview(self)
        
        snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(80)
            make.leading.greaterThanOrEqualToSuperview().offset(40)
            make.trailing.lessThanOrEqualToSuperview().offset(-40)
            make.width.lessThanOrEqualTo(300)
        }
        
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.8, y: 0.8).translatedBy(x: 0, y: -20)
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.alpha = 1
            self.transform = .identity
        }
        
        autoHideTimer?.invalidate()
        autoHideTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { [weak self] _ in
            self?.remove()
        }
    }
    
    func remove() {
        autoHideTimer?.invalidate()
        autoHideTimer = nil
        
        UIView.animate(withDuration: 0.3) {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.8, y: 0.8).translatedBy(x: 0, y: -20)
        } completion: { _ in
            self.removeFromSuperview()
        }
    }
}

