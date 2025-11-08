import UIKit
import SnapKit

class VortexModalPanel: UIView {
    private let panelContent = UIView()
    private let headerText = UILabel()
    private let bodyText = UILabel()
    private let actionContainer = UIStackView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        configurePanel()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configurePanel()
    }
    
    private func configurePanel() {
        backgroundColor = UIColor.black.withAlphaComponent(0.6)
        
        panelContent.backgroundColor = UIColor(red: 0.15, green: 0.15, blue: 0.2, alpha: 1.0)
        panelContent.layer.cornerRadius = 20
        panelContent.layer.shadowColor = UIColor.black.cgColor
        panelContent.layer.shadowOffset = CGSize(width: 0, height: 4)
        panelContent.layer.shadowRadius = 12
        panelContent.layer.shadowOpacity = 0.5
        addSubview(panelContent)
        
        headerText.font = UIFont.boldSystemFont(ofSize: 24)
        headerText.textColor = .white
        headerText.textAlignment = .center
        headerText.numberOfLines = 0
        panelContent.addSubview(headerText)
        
        bodyText.font = UIFont.systemFont(ofSize: 16)
        bodyText.textColor = UIColor(white: 0.9, alpha: 1.0)
        bodyText.textAlignment = .center
        bodyText.numberOfLines = 0
        panelContent.addSubview(bodyText)
        
        actionContainer.axis = .horizontal
        actionContainer.distribution = .fillEqually
        actionContainer.spacing = 12
        panelContent.addSubview(actionContainer)
        
        panelContent.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalToSuperview().multipliedBy(0.8)
            make.width.lessThanOrEqualTo(400)
        }
        
        headerText.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        bodyText.snp.makeConstraints { make in
            make.top.equalTo(headerText.snp.bottom).offset(16)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        actionContainer.snp.makeConstraints { make in
            make.top.equalTo(bodyText.snp.bottom).offset(24)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().offset(-20)
            make.height.equalTo(50)
        }
    }
    
    func setupContent(header: String, body: String, actions: [(title: String, handler: () -> Void)]) {
        headerText.text = header
        bodyText.text = body
        
        actionContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for (index, actionInfo) in actions.enumerated() {
            let actionButton = buildActionButton(text: actionInfo.title, primary: index == 0)
            actionButton.addAction(UIAction { _ in
                self.hide()
                actionInfo.handler()
            }, for: .touchUpInside)
            actionContainer.addArrangedSubview(actionButton)
        }
    }
    
    private func buildActionButton(text: String, primary: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(text, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        button.layer.cornerRadius = 12
        
        if primary {
            button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0)
            button.setTitleColor(.white, for: .normal)
        } else {
            button.backgroundColor = UIColor(white: 0.3, alpha: 1.0)
            button.setTitleColor(.white, for: .normal)
        }
        
        return button
    }
    
    func display(in view: UIView) {
        frame = view.bounds
        view.addSubview(self)
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.alpha = 1
            self.transform = .identity
        }
    }
    
    func hide() {
        UIView.animate(withDuration: 0.2) {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        } completion: { _ in
            self.removeFromSuperview()
        }
    }
}

