import Foundation

class VortexCollectionBuilder {
    static func assembleCompleteCollection() -> [VortexTile] {
        var collection: [VortexTile] = []
        
        for category in VortexTileCategory.allCases {
            for number in 1...9 {
                for _ in 0..<4 {
                    collection.append(VortexTile(kind: .regular(category, number)))
                }
            }
        }
        
        for number in 1...7 {
            for _ in 0..<4 {
                collection.append(VortexTile(kind: .unique(number)))
            }
        }
        
        return collection.shuffled()
    }
    
    static func distributeTiles(from collection: inout [VortexTile], quantity: Int) -> [VortexTile] {
        guard collection.count >= quantity else { return [] }
        let distributed = Array(collection.prefix(quantity))
        collection.removeFirst(quantity)
        return distributed
    }
}

