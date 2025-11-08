import Foundation

struct VortexMoveResult {
    let valid: Bool
    let pointsEarned: Bool
    let scorer: Bool?
}

class VortexMatchController {
    var humanTiles: [VortexTile] = []
    var aiTiles: [VortexTile] = []
    var humanPoints: Int = 0
    var aiPoints: Int = 0
    var activePlayer: Bool = true
    var previousTile: VortexTile?
    var remainingTiles: [VortexTile] = []
    var playStyle: VortexPlayStyle
    private var humanMoved: Bool = false
    private var aiMoved: Bool = false
    
    init(playStyle: VortexPlayStyle) {
        self.playStyle = playStyle
        initializeMatch()
    }
    
    func initializeMatch() {
        remainingTiles = VortexCollectionBuilder.assembleCompleteCollection()
        humanTiles = VortexCollectionBuilder.distributeTiles(from: &remainingTiles, quantity: 10)
        aiTiles = VortexCollectionBuilder.distributeTiles(from: &remainingTiles, quantity: 10)
        humanPoints = 0
        aiPoints = 0
        activePlayer = Bool.random()
        previousTile = nil
        humanMoved = false
        aiMoved = false
    }
    
    func executeMove(_ tile: VortexTile, byHuman: Bool) -> VortexMoveResult {
        if byHuman {
            guard let position = humanTiles.firstIndex(of: tile) else {
                return VortexMoveResult(valid: false, pointsEarned: false, scorer: nil)
            }
            humanTiles.remove(at: position)
            humanMoved = true
        } else {
            guard let position = aiTiles.firstIndex(of: tile) else {
                return VortexMoveResult(valid: false, pointsEarned: false, scorer: nil)
            }
            aiTiles.remove(at: position)
            aiMoved = true
        }
        
        var matched = false
        var scorer: Bool? = nil
        
        if let priorTile = previousTile {
            if let priorValue = priorTile.value, let currentValue = tile.value {
                if priorValue + currentValue == 10 {
                    if byHuman {
                        humanPoints += 10
                        scorer = true
                    } else {
                        aiPoints += 10
                        scorer = false
                    }
                    matched = true
                    previousTile = nil
                }
            }
        }
        
        if !matched {
            previousTile = tile
        }
        
        if playStyle == .round && humanMoved && aiMoved && !remainingTiles.isEmpty {
            if !remainingTiles.isEmpty {
                let newHumanTile = remainingTiles.removeFirst()
                humanTiles.append(newHumanTile)
            }
            if !remainingTiles.isEmpty {
                let newAiTile = remainingTiles.removeFirst()
                aiTiles.append(newAiTile)
            }
            humanMoved = false
            aiMoved = false
        }
        
        return VortexMoveResult(valid: true, pointsEarned: matched, scorer: scorer)
    }
    
    func checkCompletion() -> Bool {
        if playStyle == .single {
            return humanTiles.isEmpty && aiTiles.isEmpty
        } else {
            if remainingTiles.isEmpty {
                return humanTiles.isEmpty || aiTiles.isEmpty
            }
            return false
        }
    }
    
    func determineVictor() -> String {
        if humanPoints > aiPoints {
            return "Player"
        } else if aiPoints > humanPoints {
            return "Computer"
        } else {
            return "Draw"
        }
    }
}

