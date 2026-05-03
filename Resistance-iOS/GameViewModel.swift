import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var screen: GameScreen = .home
    @Published var players: [Player] = []
    @Published var missions: [Mission] = []
    @Published var currentMissionIndex: Int = 0
    @Published var leaderIndex: Int = 0
    @Published var rejectionCount: Int = 0
    @Published var spyCount: Int = 2
    
    @Published var selectedPlayerIds: Set<UUID> = []
    @Published var votingResults: [UUID: Bool] = [:]
    @Published var missionActions: [Bool] = []
    
    @Published var lastMissionResult: (success: Int, fail: Int, passed: Bool)? = nil
    
    
    var currentLeader: Player? {
        guard !players.isEmpty else { return nil }
        return players[leaderIndex]
    }
    
    var currentMission: Mission? {
        guard currentMissionIndex < missions.count else { return nil }
        return missions[currentMissionIndex]
    }
    
    func startGame() {
        let config = GameConfig.config(for: players.count)
        
        // Assign roles
        var roles: [Role] = Array(repeating: .infiltrator, count: spyCount) + Array(repeating: .agent, count: players.count - spyCount)
        roles.shuffle()
        
        for i in 0..<players.count {
            players[i].role = roles[i]
            players[i].isRevealed = false
        }
        
        // Initialize missions
        missions = config.missionSizes.enumerated().map { (index, size) in
            Mission(size: size, requiresTwoFails: index == 3 && config.mission4TwoFails)
        }
        
        currentMissionIndex = 0
        leaderIndex = Int.random(in: 0..<players.count)
        rejectionCount = 0
        screen = .reveal
    }
    
    func nextLeader() {
        leaderIndex = (leaderIndex + 1) % players.count
    }
    
    func processMissionAction(success: Bool) {
        missionActions.append(success)
        
        if missionActions.count == selectedPlayerIds.count {
            let failCount = missionActions.filter { !$0 }.count
            let requiresTwo = currentMission?.requiresTwoFails ?? false
            let passed = requiresTwo ? failCount < 2 : failCount == 0
            
            // Store results in the mission object
            missions[currentMissionIndex].results = missionActions
            missions[currentMissionIndex].status = passed ? .success : .fail
            
            lastMissionResult = (success: missionActions.filter { $0 }.count, fail: failCount, passed: passed)
            
            missionActions = []
            screen = .result
        }
    }
    
    func nextMission() {
        if missions.filter({ $0.status == .success }).count >= 3 || missions.filter({ $0.status == .fail }).count >= 3 {
            screen = .gameOver
        } else {
            currentMissionIndex += 1
            selectedPlayerIds = []
            rejectionCount = 0
            nextLeader()
            screen = .game
        }
    }
    
    func resetGame() {
        screen = .home
        players = []
        missions = []
        currentMissionIndex = 0
        rejectionCount = 0
        selectedPlayerIds = []
        missionActions = []
    }
}

enum GameScreen {
    case home, setup, reveal, game, result, gameOver
}
