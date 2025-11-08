import Foundation

enum VortexPlayStyle: String, Codable {
    case single = "Single"
    case round = "Round"
}

struct VortexPlayResult: Codable {
    let style: VortexPlayStyle
    let humanPoints: Int
    let aiPoints: Int
    let date: Date
    let victor: String
    
    init(style: VortexPlayStyle, humanPoints: Int, aiPoints: Int) {
        self.style = style
        self.humanPoints = humanPoints
        self.aiPoints = aiPoints
        self.date = Date()
        self.victor = humanPoints > aiPoints ? "Player" : (aiPoints > humanPoints ? "Computer" : "Draw")
    }
}

