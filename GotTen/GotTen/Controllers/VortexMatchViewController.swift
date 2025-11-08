import UIKit
import SnapKit

class VortexMatchViewController: UIViewController {
    private let backgroundImage = UIImageView()
    private let matchController: VortexMatchController
    private let humanTilesContainer = UIView()
    private let aiTilesContainer = UIView()
    private let centerDisplayArea = UIView()
    private let humanPointsLabel = UILabel()
    private let aiPointsLabel = UILabel()
    private let activePlayerLabel = UILabel()
    private let remainingTilesLabel = UILabel()
    private let previousTileDisplay = VortexTileDisplay(tile: nil)
    private var humanTileDisplays: [VortexTileDisplay] = []
    private var aiTileDisplays: [VortexTileDisplay] = []
    private let exitButton = UIButton(type: .system)
    
    init(playStyle: VortexPlayStyle) {
        self.matchController = VortexMatchController(playStyle: playStyle)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        buildInterface()
        refreshActivePlayerDisplay()
        if matchController.playStyle == .round {
            remainingTilesLabel.text = "Deck: \(matchController.remainingTiles.count) cards"
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if humanTileDisplays.isEmpty {
            startMatch()
        }
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    private func buildInterface() {
        view.backgroundColor = .black
        
        backgroundImage.image = UIImage(named: "gamebsck")
        backgroundImage.contentMode = .scaleAspectFill
        view.addSubview(backgroundImage)
        backgroundImage.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let darkOverlay = UIView()
        darkOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        view.addSubview(darkOverlay)
        darkOverlay.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        exitButton.setTitle("← Back", for: .normal)
        exitButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        exitButton.setTitleColor(.white, for: .normal)
        exitButton.addTarget(self, action: #selector(handleExit), for: .touchUpInside)
        view.addSubview(exitButton)
        
        activePlayerLabel.font = UIFont.boldSystemFont(ofSize: 20)
        activePlayerLabel.textColor = .white
        activePlayerLabel.textAlignment = .center
        activePlayerLabel.layer.shadowColor = UIColor.black.cgColor
        activePlayerLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        activePlayerLabel.layer.shadowRadius = 2
        activePlayerLabel.layer.shadowOpacity = 0.8
        view.addSubview(activePlayerLabel)
        
        humanPointsLabel.font = UIFont.boldSystemFont(ofSize: 24)
        humanPointsLabel.textColor = UIColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
        humanPointsLabel.textAlignment = .center
        view.addSubview(humanPointsLabel)
        
        aiPointsLabel.font = UIFont.boldSystemFont(ofSize: 24)
        aiPointsLabel.textColor = UIColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1.0)
        aiPointsLabel.textAlignment = .center
        view.addSubview(aiPointsLabel)
        
        remainingTilesLabel.font = UIFont.boldSystemFont(ofSize: 18)
        remainingTilesLabel.textColor = UIColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 1.0)
        remainingTilesLabel.textAlignment = .center
        remainingTilesLabel.layer.shadowColor = UIColor.black.cgColor
        remainingTilesLabel.layer.shadowOffset = CGSize(width: 0, height: 1)
        remainingTilesLabel.layer.shadowRadius = 2
        remainingTilesLabel.layer.shadowOpacity = 0.8
        remainingTilesLabel.isHidden = matchController.playStyle != .round
        view.addSubview(remainingTilesLabel)
        
        centerDisplayArea.backgroundColor = UIColor(white: 0.1, alpha: 0.6)
        centerDisplayArea.layer.cornerRadius = 12
        view.addSubview(centerDisplayArea)
        
        let centerTitle = UILabel()
        centerTitle.text = "Last Played"
        centerTitle.font = UIFont.systemFont(ofSize: 14)
        centerTitle.textColor = .white
        centerTitle.textAlignment = .center
        centerDisplayArea.addSubview(centerTitle)
        
        centerDisplayArea.addSubview(previousTileDisplay)
        
        humanTilesContainer.backgroundColor = UIColor(white: 0.1, alpha: 0.5)
        humanTilesContainer.layer.cornerRadius = 12
        view.addSubview(humanTilesContainer)
        
        aiTilesContainer.backgroundColor = UIColor(white: 0.1, alpha: 0.5)
        aiTilesContainer.layer.cornerRadius = 12
        view.addSubview(aiTilesContainer)
        
        exitButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(10)
            make.leading.equalToSuperview().offset(20)
        }
        
        activePlayerLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(10)
            make.centerX.equalToSuperview()
        }
        
        let deviceIsPad = UIDevice.current.userInterfaceIdiom == .pad
        let viewHeight = view.bounds.height
        let isCompatibilityMode = deviceIsPad && view.bounds.width < 500
        let topLabelSpacing: CGFloat = isCompatibilityMode ? 10 : 15
        
        aiPointsLabel.snp.makeConstraints { make in
            make.top.equalTo(activePlayerLabel.snp.bottom).offset(topLabelSpacing)
            make.centerX.equalToSuperview()
        }
        
        remainingTilesLabel.snp.makeConstraints { make in
            make.top.equalTo(aiPointsLabel.snp.bottom).offset(6)
            make.centerX.equalToSuperview()
        }
        
        // Adjust sizes based on available screen space
        let containerHeight: CGFloat
        let centerTileWidth: CGFloat
        let centerTileHeight: CGFloat
        let centerAreaWidth: CGFloat
        let centerAreaHeight: CGFloat
        
        if isCompatibilityMode || (!deviceIsPad && viewHeight < 700) {
            // Compact mode for compatibility or small screens
            containerHeight = 140
            centerTileWidth = 80
            centerTileHeight = 95
            centerAreaWidth = 100
            centerAreaHeight = 130
        } else if deviceIsPad {
            // Full iPad mode
            containerHeight = 240
            centerTileWidth = 140
            centerTileHeight = 170
            centerAreaWidth = 160
            centerAreaHeight = 200
        } else {
            // Regular iPhone mode
            containerHeight = 180
            centerTileWidth = 100
            centerTileHeight = 120
            centerAreaWidth = 120
            centerAreaHeight = 160
        }
        
        // Adjust spacing based on screen size
        let verticalSpacing: CGFloat = isCompatibilityMode || (!deviceIsPad && viewHeight < 700) ? 12 : 20
        let labelSpacing: CGFloat = isCompatibilityMode || (!deviceIsPad && viewHeight < 700) ? 8 : 15
        
        aiTilesContainer.snp.makeConstraints { make in
            make.top.greaterThanOrEqualTo(exitButton.snp.bottom).offset(8)
            make.top.equalTo(remainingTilesLabel.snp.bottom).offset(labelSpacing).priority(.high)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(containerHeight)
        }
        
        centerDisplayArea.snp.makeConstraints { make in
            make.top.equalTo(aiTilesContainer.snp.bottom).offset(verticalSpacing)
            make.centerX.equalToSuperview()
            make.width.equalTo(centerAreaWidth)
            make.height.equalTo(centerAreaHeight)
        }
        
        centerTitle.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(6)
            make.leading.trailing.equalToSuperview()
        }
        
        previousTileDisplay.snp.makeConstraints { make in
            make.top.equalTo(centerTitle.snp.bottom).offset(6)
            make.centerX.equalToSuperview()
            make.width.equalTo(centerTileWidth)
            make.height.equalTo(centerTileHeight)
        }
        
        humanPointsLabel.snp.makeConstraints { make in
            make.top.equalTo(centerDisplayArea.snp.bottom).offset(verticalSpacing)
            make.centerX.equalToSuperview()
        }
        
        humanTilesContainer.snp.makeConstraints { make in
            make.top.equalTo(humanPointsLabel.snp.bottom).offset(labelSpacing)
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(containerHeight)
            make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-15)
        }
    }
    
    private func startMatch() {
        refreshInterface()
        
        if !matchController.activePlayer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.executeAiMove()
            }
        }
    }
    
    private func refreshActivePlayerDisplay() {
        activePlayerLabel.text = matchController.activePlayer ? "Your Turn" : "Computer's Turn"
    }
    
    private func refreshInterface() {
        refreshActivePlayerDisplay()
        humanPointsLabel.text = "Player: \(matchController.humanPoints)"
        aiPointsLabel.text = "Computer: \(matchController.aiPoints)"
        
        if matchController.playStyle == .round {
            remainingTilesLabel.text = "Deck: \(matchController.remainingTiles.count) cards"
            remainingTilesLabel.isHidden = false
        } else {
            remainingTilesLabel.isHidden = true
        }
        
        if let priorTile = matchController.previousTile {
            previousTileDisplay.refreshTile(priorTile, hidden: false)
            previousTileDisplay.isHidden = false
        } else {
            previousTileDisplay.isHidden = true
        }
        
        arrangeHumanTiles()
        arrangeAiTiles()
    }
    
    private func computeTileDimensions() -> (width: CGFloat, height: CGFloat, gap: CGFloat) {
        let viewWidth = view.bounds.width
        let viewHeight = view.bounds.height
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        
        // Detect compatibility mode: if running on iPad but screen is iPhone-sized
        let isCompatibilityMode = isPad && viewWidth < 500
        
        if isCompatibilityMode || (!isPad && viewHeight < 700) {
            // Compact mode: smaller tiles for compatibility mode or small iPhone screens
            let usableWidth = viewWidth - 50
            let tileWidth = (usableWidth - 4 * 6) / 5
            let tileHeight = tileWidth * 1.15
            return (tileWidth, tileHeight, 6)
        } else if isPad {
            // Full iPad mode
            let usableWidth = viewWidth - 80
            let tileWidth = (usableWidth - 4 * 12) / 5
            let tileHeight = tileWidth * 1.25
            return (tileWidth, tileHeight, 12)
        } else {
            // Regular iPhone mode
            let usableWidth = viewWidth - 60
            let tileWidth = (usableWidth - 4 * 8) / 5
            let tileHeight = tileWidth * 1.2
            return (tileWidth, tileHeight, 8)
        }
    }
    
    private func arrangeHumanTiles() {
        humanTileDisplays.forEach { $0.removeFromSuperview() }
        humanTileDisplays.removeAll()
        
        let (tileWidth, tileHeight, gap) = computeTileDimensions()
        let columns = 5
        
        for (position, tile) in matchController.humanTiles.enumerated() {
            let rowIndex = position / columns
            let columnIndex = position % columns
            
            let tileDisplay = VortexTileDisplay(tile: tile, hiddenState: false)
            tileDisplay.tapHandler = { [weak self] in
                self?.handleHumanTileSelection(tile)
            }
            tileDisplay.toggleInteraction(matchController.activePlayer && !matchController.checkCompletion())
            humanTilesContainer.addSubview(tileDisplay)
            
            let xPosition = CGFloat(columnIndex) * (tileWidth + gap) + gap
            let yPosition = CGFloat(rowIndex) * (tileHeight + gap) + gap
            
            tileDisplay.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(xPosition)
                make.top.equalToSuperview().offset(yPosition)
                make.width.equalTo(tileWidth)
                make.height.equalTo(tileHeight)
            }
            
            humanTileDisplays.append(tileDisplay)
        }
    }
    
    private func arrangeAiTiles() {
        aiTileDisplays.forEach { $0.removeFromSuperview() }
        aiTileDisplays.removeAll()
        
        let (tileWidth, tileHeight, gap) = computeTileDimensions()
        let columns = 5
        
        for (position, _) in matchController.aiTiles.enumerated() {
            let rowIndex = position / columns
            let columnIndex = position % columns
            
            let tileDisplay = VortexTileDisplay(tile: nil, hiddenState: true)
            aiTilesContainer.addSubview(tileDisplay)
            
            let xPosition = CGFloat(columnIndex) * (tileWidth + gap) + gap
            let yPosition = CGFloat(rowIndex) * (tileHeight + gap) + gap
            
            tileDisplay.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(xPosition)
                make.top.equalToSuperview().offset(yPosition)
                make.width.equalTo(tileWidth)
                make.height.equalTo(tileHeight)
            }
            
            aiTileDisplays.append(tileDisplay)
        }
    }
    
    private func handleHumanTileSelection(_ tile: VortexTile) {
        guard matchController.activePlayer && !matchController.checkCompletion() else { return }
        
        let moveResult = matchController.executeMove(tile, byHuman: true)
        if moveResult.valid {
            if moveResult.pointsEarned, let scorer = moveResult.scorer {
                displayPointsNotification(forHuman: scorer)
            }
            
            matchController.activePlayer.toggle()
            refreshInterface()
            
            if matchController.checkCompletion() {
                concludeMatch()
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.executeAiMove()
                }
            }
        }
    }
    
    private func executeAiMove() {
        guard !matchController.activePlayer && !matchController.checkCompletion() else { return }
        
        var chosenTile: VortexTile?
        
        if let priorTile = matchController.previousTile, let priorValue = priorTile.value {
            let neededValue = 10 - priorValue
            chosenTile = matchController.aiTiles.first { tile in
                tile.value == neededValue
            }
        }
        
        if chosenTile == nil {
            chosenTile = matchController.aiTiles.randomElement()
        }
        
        guard let tileToPlay = chosenTile else { return }
        
        let moveResult = matchController.executeMove(tileToPlay, byHuman: false)
        if moveResult.valid {
            if moveResult.pointsEarned, let scorer = moveResult.scorer {
                displayPointsNotification(forHuman: scorer)
            }
            
            matchController.activePlayer.toggle()
            refreshInterface()
            
            if matchController.checkCompletion() {
                concludeMatch()
            }
        }
    }
    
    private func displayPointsNotification(forHuman: Bool) {
        let banner = VortexNotificationBanner()
        let notificationText = forHuman ? "Player +10" : "Computer +10"
        banner.setupMessage(notificationText, forHuman: forHuman)
        banner.present(in: view, duration: 2.0)
    }
    
    private func concludeMatch() {
        let result = VortexPlayResult(
            style: matchController.playStyle,
            humanPoints: matchController.humanPoints,
            aiPoints: matchController.aiPoints
        )
        VortexArchiveHandler.archiveResult(result)
        
        let victor = matchController.determineVictor()
        let resultMessage = """
        Game Over!
        
        Player: \(matchController.humanPoints)
        Computer: \(matchController.aiPoints)
        
        Winner: \(victor)
        """
        
        let panel = VortexModalPanel()
        panel.setupContent(header: "Game Finished", body: resultMessage, actions: [
            (title: "Play Again", handler: { [weak self] in
                self?.resetMatch()
            }),
            (title: "Back to Menu", handler: { [weak self] in
                self?.dismiss(animated: true)
            })
        ])
        panel.display(in: view)
    }
    
    private func resetMatch() {
        matchController.initializeMatch()
        refreshInterface()
        
        if !matchController.activePlayer {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.executeAiMove()
            }
        }
    }
    
    @objc private func handleExit() {
        let panel = VortexModalPanel()
        panel.setupContent(header: "Quit Game?", body: "Are you sure you want to quit? Your progress will be lost.", actions: [
            (title: "Cancel", handler: {}),
            (title: "Quit", handler: { [weak self] in
                self?.dismiss(animated: true)
            })
        ])
        panel.display(in: view)
    }
}

