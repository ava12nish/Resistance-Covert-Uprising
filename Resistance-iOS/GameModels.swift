import Foundation

enum Role: String, Codable {
    case agent = "Agent"
    case infiltrator = "Infiltrator"
}

struct Player: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var role: Role?
    var isRevealed: Bool
    
    init(id: UUID = UUID(), name: String, role: Role? = nil, isRevealed: Bool = false) {
        self.id = id
        self.name = name
        self.role = role
        self.isRevealed = isRevealed
    }
}

struct Mission: Identifiable, Codable {
    let id: UUID = UUID()
    let size: Int
    var results: [Bool] = [] // true = success, false = fail
    var participants: [UUID] = []
    var status: MissionStatus = .pending
    let requiresTwoFails: Bool
    
    enum MissionStatus: String, Codable {
        case pending, active, success, fail
    }
}

struct GameConfig {
    let spyCount: Int
    let missionSizes: [Int]
    let mission4TwoFails: Bool
    
    static func config(for playerCount: Int) -> GameConfig {
        switch playerCount {
        case 5: return GameConfig(spyCount: 2, missionSizes: [2, 3, 2, 3, 3], mission4TwoFails: false)
        case 6: return GameConfig(spyCount: 2, missionSizes: [2, 3, 4, 3, 4], mission4TwoFails: false)
        case 7: return GameConfig(spyCount: 3, missionSizes: [2, 3, 3, 4, 4], mission4TwoFails: true)
        case 8: return GameConfig(spyCount: 3, missionSizes: [3, 4, 4, 5, 5], mission4TwoFails: true)
        case 9: return GameConfig(spyCount: 3, missionSizes: [3, 4, 4, 5, 5], mission4TwoFails: true)
        case 10: return GameConfig(spyCount: 4, missionSizes: [3, 4, 4, 5, 5], mission4TwoFails: true)
        default: return GameConfig(spyCount: 2, missionSizes: [2, 3, 2, 3, 3], mission4TwoFails: false)
        }
    }
}
