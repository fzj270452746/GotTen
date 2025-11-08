import Foundation

class VortexArchiveHandler {
    private static let archiveKey = "VortexGameArchive"
    
    static func archiveResult(_ result: VortexPlayResult) {
        var archive = retrieveArchive()
        archive.append(result)
        if archive.count > 50 {
            archive.removeFirst(archive.count - 50)
        }
        
        if let encoded = try? JSONEncoder().encode(archive) {
            UserDefaults.standard.set(encoded, forKey: archiveKey)
        }
    }
    
    static func retrieveArchive() -> [VortexPlayResult] {
        guard let data = UserDefaults.standard.data(forKey: archiveKey),
              let archive = try? JSONDecoder().decode([VortexPlayResult].self, from: data) else {
            return []
        }
        return archive
    }
    
    static func purgeArchive() {
        UserDefaults.standard.removeObject(forKey: archiveKey)
    }
}

