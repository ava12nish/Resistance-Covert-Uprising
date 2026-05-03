import SwiftUI

struct RoleRevealView: View {
    @ObservedObject var viewModel: GameViewModel
    @AppStorage("isDarkMode") var isDarkMode = true
    @State private var revealIndex = 0
    @State private var isRevealing = false
    
    var body: some View {
        ZStack {
            NeoColors.backgroundColor(isDark: isDarkMode).edgesIgnoringSafeArea(.all)
            
            let player = viewModel.players[revealIndex]
            
            VStack(spacing: 40) {
                // Header
                VStack(spacing: 10) {
                    Text("IDENTITY VERIFICATION")
                        .font(.system(size: 12, weight: .black))
                        .foregroundColor(NeoColors.primary)
                    
                    Text("PASS DEVICE TO:")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(NeoColors.textColor(isDark: isDarkMode).opacity(0.6))
                    
                    Text(player.name.uppercased())
                        .font(.system(size: 36, weight: .black))
                        .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                        .padding()
                        .background(NeoColors.surfaceColor(isDark: isDarkMode))
                        .brutalBorder()
                        .brutalShadow(color: NeoColors.primary.opacity(0.2))
                }
                .padding(.top, 40)
                
                Spacer()
                
                if !isRevealing {
                    Button(action: { withAnimation(.spring()) { isRevealing = true } }) {
                        VStack(spacing: 20) {
                            Image(systemName: "hand.tap.fill")
                                .font(.system(size: 50))
                            Text("HOLD TO REVEAL ROLE")
                                .font(.system(size: 18, weight: .black))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                        .background(NeoColors.primary)
                        .foregroundColor(.black)
                        .brutalBorder()
                        .brutalShadow()
                    }
                    .padding(40)
                } else {
                    roleCard(for: player)
                }
                
                Spacer()
                
                if isRevealing {
                    Button(action: nextPlayer) {
                        Text(revealIndex + 1 < viewModel.players.count ? "NEXT OPERATIVE" : "START SQUAD DEPLOYMENT")
                            .font(.system(size: 18, weight: .black))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(NeoColors.textColor(isDark: isDarkMode))
                            .foregroundColor(NeoColors.backgroundColor(isDark: isDarkMode))
                            .brutalBorder()
                            .brutalShadow()
                    }
                    .padding(40)
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
    
    @ViewBuilder
    func roleCard(for player: Player) -> some View {
        VStack(spacing: 25) {
            Image(systemName: player.role == .agent ? "shield.fill" : "eye.trianglebadge.exclamationmark.fill")
                .font(.system(size: 80))
                .foregroundColor(player.role == .agent ? NeoColors.agent : NeoColors.infiltrator)
            
            Text(player.role == .agent ? "AGENT" : "INFILTRATOR")
                .font(.system(size: 40, weight: .black))
                .foregroundColor(player.role == .agent ? NeoColors.agent : NeoColors.infiltrator)
            
            Text(player.role == .agent ? "Protect the Resistance. Complete missions." : "Sabotage the Resistance. Stay hidden.")
                .font(.system(size: 14, weight: .bold))
                .multilineTextAlignment(.center)
                .foregroundColor(NeoColors.textColor(isDark: isDarkMode).opacity(0.7))
                .padding(.horizontal)
            
            if player.role == .infiltrator {
                VStack(spacing: 10) {
                    Text("YOUR CO-CONSPIRATORS:")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(NeoColors.infiltrator)
                    
                    let otherSpies = viewModel.players.filter { $0.role == .infiltrator && $0.id != player.id }
                    ForEach(otherSpies) { spy in
                        Text(spy.name.uppercased())
                            .font(.system(size: 18, weight: .black))
                            .foregroundColor(NeoColors.infiltrator)
                    }
                    
                    if otherSpies.isEmpty {
                        Text("YOU ARE OPERATING ALONE")
                            .font(.system(size: 14, weight: .black))
                            .foregroundColor(NeoColors.infiltrator)
                    }
                }
                .padding()
                .background(NeoColors.infiltrator.opacity(0.1))
                .brutalBorder(color: NeoColors.infiltrator, width: 2)
            }
        }
        .padding(40)
        .background(NeoColors.surfaceColor(isDark: isDarkMode))
        .brutalBorder(color: player.role == .agent ? NeoColors.agent : NeoColors.infiltrator, width: 4)
        .brutalShadow(color: player.role == .agent ? NeoColors.agent.opacity(0.3) : NeoColors.infiltrator.opacity(0.3))
    }
    
    func nextPlayer() {
        if revealIndex + 1 < viewModel.players.count {
            withAnimation(.spring()) {
                revealIndex += 1
                isRevealing = false
            }
        } else {
            viewModel.screen = .game
        }
    }
}
