import SwiftUI

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    @AppStorage("isDarkMode") var isDarkMode = true
    @State private var isVoting = false
    @State private var isMissionAction = false
    @State private var votingStep = 0
    @State private var missionActionStep = 0
    @State private var votes: [UUID: Bool] = [:]
    
    var body: some View {
        ZStack {
            NeoColors.backgroundColor(isDark: isDarkMode).edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 0) {
                // Mission Progress Bar
                HStack(spacing: 10) {
                    ForEach(0..<viewModel.missions.count, id: \.self) { idx in
                        let mission = viewModel.missions[idx]
                        VStack(spacing: 4) {
                            ZStack {
                                Rectangle()
                                    .fill(mission.status == .success ? NeoColors.agent : (mission.status == .fail ? NeoColors.infiltrator : NeoColors.surfaceColor(isDark: isDarkMode)))
                                    .frame(height: 40)
                                    .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode), width: 2)
                                
                                Text("\(mission.size)")
                                    .font(.system(size: 18, weight: .black))
                                    .foregroundColor(mission.status == .pending ? NeoColors.textColor(isDark: isDarkMode) : .white)
                            }
                            
                            if idx == viewModel.currentMissionIndex {
                                Rectangle()
                                    .fill(NeoColors.primary)
                                    .frame(height: 4)
                            }
                        }
                    }
                }
                .padding()
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .border(width: 3, edges: [.bottom], color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
                
                // Status Bar (Rejections)
                HStack {
                    Text("SECURE VOTES:")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.gray)
                    ForEach(0..<5) { i in
                        Rectangle()
                            .fill(i < viewModel.rejectionCount ? NeoColors.infiltrator : NeoColors.primary.opacity(0.1))
                            .frame(width: 20, height: 10)
                            .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.2), width: 1)
                    }
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(NeoColors.backgroundColor(isDark: isDarkMode).opacity(0.5))
                
                // Main Area
                ScrollView {
                    VStack(spacing: 25) {
                        // Leader Card
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("OPERATIONS LEADER")
                                    .font(.system(size: 10, weight: .black))
                                    .foregroundColor(.black)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(NeoColors.primary)
                                    .brutalBorder(width: 1)
                                Spacer()
                            }
                            
                            HStack(spacing: 20) {
                                Text(viewModel.currentLeader?.name.uppercased() ?? "")
                                    .font(.system(size: 28, weight: .black))
                                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                                
                                Spacer()
                                
                                Image(systemName: "star.fill")
                                    .font(.title2)
                                    .foregroundColor(NeoColors.primary)
                            }
                        }
                        .padding()
                        .background(NeoColors.surfaceColor(isDark: isDarkMode))
                        .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.2))
                        .brutalShadow(color: NeoColors.primary.opacity(0.1))
                        
                        Text("SELECT \(viewModel.currentMission?.size ?? 0) OPERATIVES")
                            .font(.system(size: 14, weight: .black))
                            .foregroundColor(NeoColors.primary)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 15)
                            .background(NeoColors.surfaceColor(isDark: isDarkMode))
                            .brutalBorder(color: NeoColors.primary, width: 2)
                        
                        // Player Selection List
                        VStack(spacing: 12) {
                            ForEach(viewModel.players) { player in
                                let isSelected = viewModel.selectedPlayerIds.contains(player.id)
                                Button(action: {
                                    if isSelected {
                                        viewModel.selectedPlayerIds.remove(player.id)
                                    } else if viewModel.selectedPlayerIds.count < (viewModel.currentMission?.size ?? 0) {
                                        viewModel.selectedPlayerIds.insert(player.id)
                                    }
                                }) {
                                    HStack {
                                        Text(player.name.uppercased())
                                            .font(.system(size: 16, weight: .black))
                                        Spacer()
                                        Rectangle()
                                            .fill(isSelected ? NeoColors.primary : Color.clear)
                                            .frame(width: 24, height: 24)
                                            .brutalBorder(color: isSelected ? NeoColors.primary : NeoColors.textColor(isDark: isDarkMode).opacity(0.3), width: 2)
                                            .overlay(isSelected ? Image(systemName: "checkmark").foregroundColor(.black).font(.system(size: 12, weight: .black)) : nil)
                                    }
                                    .padding()
                                    .background(isSelected ? NeoColors.primary.opacity(0.1) : NeoColors.surfaceColor(isDark: isDarkMode))
                                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                                    .brutalBorder(color: isSelected ? NeoColors.primary : NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
                                    .brutalShadow(color: isSelected ? NeoColors.primary.opacity(0.2) : Color.clear, offset: isSelected ? 4 : 0)
                                }
                            }
                        }
                    }
                    .padding()
                }
                
                // Submit Button
                Button(action: { 
                    withAnimation {
                        isVoting = true
                        votingStep = 0
                        votes = [:]
                    }
                }) {
                    Text("PROPOSE SQUAD")
                        .font(.system(size: 18, weight: .black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(viewModel.selectedPlayerIds.count == (viewModel.currentMission?.size ?? 0) ? NeoColors.primary : Color.gray.opacity(0.3))
                        .foregroundColor(.black)
                        .brutalBorder()
                        .brutalShadow()
                }
                .disabled(viewModel.selectedPlayerIds.count != (viewModel.currentMission?.size ?? 0))
                .padding()
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .border(width: 2, edges: [.top], color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
            }
            
            if isVoting {
                votingOverlay
            }
            
            if isMissionAction {
                missionActionOverlay
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
    
    var votingOverlay: some View {
        let player = viewModel.players[votingStep]
        
        return Color.black.opacity(0.95).edgesIgnoringSafeArea(.all).overlay(
            VStack(spacing: 30) {
                Text(player.name.uppercased())
                    .font(.system(size: 32, weight: .black))
                    .padding()
                    .background(NeoColors.warning)
                    .foregroundColor(.black)
                    .brutalBorder()
                    .brutalShadow()
                
                Text("AUTHORIZE THIS SQUAD?")
                    .font(.system(size: 18, weight: .black))
                    .foregroundColor(.white)
                
                VStack(spacing: 20) {
                    Button(action: { handleVote(approve: true) }) {
                        Text("AUTHORIZE")
                            .font(.system(size: 20, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(NeoColors.agent)
                            .foregroundColor(.white)
                            .brutalBorder()
                            .brutalShadow()
                    }
                    
                    Button(action: { handleVote(approve: false) }) {
                        Text("REJECT")
                            .font(.system(size: 20, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(NeoColors.infiltrator)
                            .foregroundColor(.white)
                            .brutalBorder()
                            .brutalShadow()
                    }
                }
                .padding(.horizontal, 40)
            }
        )
    }
    
    var missionActionOverlay: some View {
        let selectedIds = Array(viewModel.selectedPlayerIds)
        let playerId = selectedIds[missionActionStep]
        let player = viewModel.players.first(where: { $0.id == playerId })!
        
        return Color.black.opacity(0.98).edgesIgnoringSafeArea(.all).overlay(
            VStack(spacing: 40) {
                Text(player.name.uppercased())
                    .font(.system(size: 32, weight: .black))
                    .padding()
                    .background(NeoColors.primary)
                    .foregroundColor(.black)
                    .brutalBorder()
                    .brutalShadow()
                
                VStack(spacing: 10) {
                    Text("SECRET MISSION ACTION")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.white)
                    
                    Text("AGENTS MUST CHOOSE SUCCESS\nINFILTRATORS MAY CHOOSE EITHER")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                
                VStack(spacing: 25) {
                    Button(action: { submitAction(success: true) }) {
                        Text("SUCCESS")
                            .font(.system(size: 32, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(NeoColors.agent)
                            .foregroundColor(.white)
                            .brutalBorder()
                            .brutalShadow()
                    }
                    
                    Button(action: { submitAction(success: false) }) {
                        Text("FAIL")
                            .font(.system(size: 32, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(NeoColors.infiltrator)
                            .foregroundColor(.white)
                            .brutalBorder()
                            .brutalShadow()
                    }
                }
                .padding(.horizontal, 40)
            }
        )
    }
    
    func handleVote(approve: Bool) {
        let player = viewModel.players[votingStep]
        votes[player.id] = approve
        
        if votingStep + 1 < viewModel.players.count {
            withAnimation { votingStep += 1 }
        } else {
            let approves = votes.values.filter { $0 }.count
            if approves > viewModel.players.count / 2 {
                withAnimation {
                    isVoting = false
                    isMissionAction = true
                    missionActionStep = 0
                }
            } else {
                withAnimation {
                    viewModel.rejectionCount += 1
                    isVoting = false
                    viewModel.selectedPlayerIds = []
                    viewModel.nextLeader()
                    if viewModel.rejectionCount >= 5 {
                        viewModel.screen = .gameOver
                    }
                }
            }
        }
    }
    
    func submitAction(success: Bool) {
        viewModel.processMissionAction(success: success)
        
        if missionActionStep + 1 < viewModel.selectedPlayerIds.count {
            withAnimation { missionActionStep += 1 }
        } else {
            withAnimation { isMissionAction = false }
        }
    }
}
