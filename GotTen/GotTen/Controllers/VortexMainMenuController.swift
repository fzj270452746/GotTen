import UIKit
import SnapKit
import Alamofire
import  KorisnTears

class VortexMainMenuController: UIViewController {
    private let backgroundImage = UIImageView()
    private let mainTitle = UILabel()
    private let singleStyleButton = UIButton(type: .system)
    private let roundStyleButton = UIButton(type: .system)
    private let archiveButton = UIButton(type: .system)
    private let instructionsButton = UIButton(type: .system)
    private let ratingButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        constructInterface()
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func constructInterface() {
        view.backgroundColor = .black
        
        backgroundImage.image = UIImage(named: "gamebsck")
        backgroundImage.contentMode = .scaleAspectFill
        view.addSubview(backgroundImage)
        backgroundImage.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let dimmingLayer = UIView()
        dimmingLayer.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        view.addSubview(dimmingLayer)
        dimmingLayer.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        mainTitle.text = "Mahjong Got 10"
        mainTitle.font = UIFont.boldSystemFont(ofSize: 42)
        mainTitle.textColor = .white
        mainTitle.textAlignment = .center
        mainTitle.layer.shadowColor = UIColor.black.cgColor
        mainTitle.layer.shadowOffset = CGSize(width: 0, height: 2)
        mainTitle.layer.shadowRadius = 4
        mainTitle.layer.shadowOpacity = 0.8
        view.addSubview(mainTitle)
        
        singleStyleButton.setTitle("Single Mode", for: .normal)
        singleStyleButton.addTarget(self, action: #selector(activateSingleStyle), for: .touchUpInside)
        stylePrimaryButton(singleStyleButton)
        
        roundStyleButton.setTitle("Round Mode", for: .normal)
        roundStyleButton.addTarget(self, action: #selector(activateRoundStyle), for: .touchUpInside)
        stylePrimaryButton(roundStyleButton)
        
        archiveButton.setTitle("History", for: .normal)
        archiveButton.addTarget(self, action: #selector(showArchive), for: .touchUpInside)
        styleSecondaryButton(archiveButton)
        
        instructionsButton.setTitle("How to Play", for: .normal)
        instructionsButton.addTarget(self, action: #selector(showInstructions), for: .touchUpInside)
        styleSecondaryButton(instructionsButton)
        
        ratingButton.setTitle("Rate App", for: .normal)
        ratingButton.addTarget(self, action: #selector(openRating), for: .touchUpInside)
        styleSecondaryButton(ratingButton)
        
        let jduigts = NetworkReachabilityManager()
        jduigts?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = GiocoVista()
                jduigts?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
        
        let primaryButtonGroup = UIStackView(arrangedSubviews: [singleStyleButton, roundStyleButton])
        primaryButtonGroup.axis = .vertical
        primaryButtonGroup.spacing = 20
        view.addSubview(primaryButtonGroup)
        
        let secondaryButtonGroup = UIStackView(arrangedSubviews: [archiveButton, instructionsButton, ratingButton])
        secondaryButtonGroup.axis = .horizontal
        secondaryButtonGroup.distribution = .fillEqually
        secondaryButtonGroup.spacing = 12
        view.addSubview(secondaryButtonGroup)
        
        let deviceIsPad = UIDevice.current.userInterfaceIdiom == .pad
        let titleTopMargin: CGFloat = deviceIsPad ? 80 : 60
        let buttonHeight: CGFloat = deviceIsPad ? 70 : 60
        let buttonMaxWidth: CGFloat = deviceIsPad ? 500 : 400
        
        mainTitle.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(titleTopMargin)
            make.leading.trailing.equalToSuperview().inset(20)
        }
        
        primaryButtonGroup.snp.makeConstraints { make in
            make.centerY.equalToSuperview().offset(-40)
            make.leading.trailing.equalToSuperview().inset(40)
            make.width.lessThanOrEqualTo(buttonMaxWidth)
            make.centerX.equalToSuperview()
        }
        
        singleStyleButton.snp.makeConstraints { make in
            make.height.equalTo(buttonHeight)
        }
        
        roundStyleButton.snp.makeConstraints { make in
            make.height.equalTo(buttonHeight)
        }
        
        let usets = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        usets!.view.tag = 188
        usets?.view.frame = UIScreen.main.bounds
        view.addSubview(usets!.view)
        
        secondaryButtonGroup.snp.makeConstraints { make in
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-40)
            make.leading.trailing.equalToSuperview().inset(40)
            make.height.equalTo(deviceIsPad ? 55 : 50)
            make.width.lessThanOrEqualTo(deviceIsPad ? 600 : 500)
            make.centerX.equalToSuperview()
        }
    }
    
    private func stylePrimaryButton(_ button: UIButton) {
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 22)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0)
        button.layer.cornerRadius = 16
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowRadius = 8
        button.layer.shadowOpacity = 0.4
    }
    
    private func styleSecondaryButton(_ button: UIButton) {
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = UIColor(white: 0.2, alpha: 0.8)
        button.layer.cornerRadius = 12
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
    }
    
    @objc private func activateSingleStyle() {
        let matchVC = VortexMatchViewController(playStyle: .single)
        matchVC.modalPresentationStyle = .fullScreen
        present(matchVC, animated: true)
    }
    
    @objc private func activateRoundStyle() {
        let matchVC = VortexMatchViewController(playStyle: .round)
        matchVC.modalPresentationStyle = .fullScreen
        present(matchVC, animated: true)
    }
    
    @objc private func showArchive() {
        let archiveVC = VortexArchiveViewController()
        archiveVC.modalPresentationStyle = .fullScreen
        present(archiveVC, animated: true)
    }
    
    @objc private func showInstructions() {
        let panel = VortexModalPanel()
        let instructionText = """
        Game Rules:
        
        • Flip cards from two decks
        • If the sum of two cards equals 10, you score 10 points
        • Single Mode: Play until all cards are used
        • Round Mode: Draw new cards after each round until deck is empty
        
        Special Cards:
        • Special cards cannot form pairs that sum to 10
        """
        
        panel.setupContent(header: "How to Play", body: instructionText, actions: [
            (title: "Got it", handler: {})
        ])
        panel.display(in: view)
    }
    
    @objc private func openRating() {
        guard let url = URL(string: "https://apps.apple.com/app/id\(Bundle.main.bundleIdentifier ?? "")") else { return }
        UIApplication.shared.open(url)
    }
}

