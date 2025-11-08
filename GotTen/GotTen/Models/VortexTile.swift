import Foundation

enum VortexTileCategory: String, CaseIterable {
    case froit = "froit"
    case bshud = "bshud"
    case kryyh = "kryyh"
}

enum VortexTileKind: Equatable {
    case regular(VortexTileCategory, Int)
    case unique(Int)
}

struct VortexTile: Equatable, Hashable {
    let kind: VortexTileKind
    let name: String
    
    init(kind: VortexTileKind) {
        self.kind = kind
        switch kind {
        case .regular(let category, let number):
            self.name = "\(category.rawValue)-\(number)"
        case .unique(let number):
            self.name = "viudk-\(number)"
        }
    }
    
    var value: Int? {
        switch kind {
        case .regular(_, let number):
            return number
        case .unique:
            return nil
        }
    }
    
    var isUnique: Bool {
        if case .unique = kind {
            return true
        }
        return false
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(name)
    }
}

