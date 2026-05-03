import SwiftUI

struct ResultView: View {
    @ObservedObject var viewModel: GameViewModel
    @AppStorage("isDarkMode") var isDarkMode = true
    
    var body: some View {
        ZStack {
            NeoColors.backgroundColor(isDark: isDarkMode).edgesIgnoringSafeArea(.all)
            
            let lastMission = viewModel.missions[viewModel.currentMissionIndex]
            let isSuccess = lastMission.status == .success
            
            VStack(spacing: 40) {
                Text("MISSION DATA DECLASSIFIED")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(NeoColors.primary)
                
                VStack(spacing: 20) {
                    Image(systemName: isSuccess ? "checkmark.shield.fill" : "xmark.shield.fill")
                        .font(.system(size: 80))
                        .foregroundColor(isSuccess ? NeoColors.agent : NeoColors.infiltrator)
                    
                    Text(isSuccess ? "MISSION SUCCESS" : "MISSION SABOTAGED")
                        .font(.system(size: 32, weight: .black))
                        .foregroundColor(isSuccess ? NeoColors.agent : NeoColors.infiltrator)
                }
                .padding(40)
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .brutalBorder(color: isSuccess ? NeoColors.agent : NeoColors.infiltrator, width: 4)
                .brutalShadow(color: (isSuccess ? NeoColors.agent : NeoColors.infiltrator).opacity(0.2))
                
                VStack(spacing: 15) {
                    Text("INTEL REPORT")
                        .font(.system(size: 14, weight: .black))
                        .foregroundColor(.gray)
                    
                    HStack(spacing: 20) {
                        VStack {
                            Text("\(lastMission.results.filter { $0 }.count)")
                                .font(.system(size: 24, weight: .black))
                                .foregroundColor(NeoColors.agent)
                            Text("SUCCESS")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray)
                        }
                        
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 2, height: 40)
                        
                        VStack {
                            Text("\(lastMission.results.filter { !$0 }.count)")
                                .font(.system(size: 24, weight: .black))
                                .foregroundColor(NeoColors.infiltrator)
                            Text("FAIL")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(NeoColors.surfaceColor(isDark: isDarkMode))
                    .brutalBorder()
                }
                
                Button(action: { viewModel.nextMission() }) {
                    Text("CONTINUE OPERATION")
                        .font(.system(size: 18, weight: .black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(NeoColors.primary)
                        .foregroundColor(.black)
                        .brutalBorder()
                        .brutalShadow()
                }
                .padding(.horizontal, 40)
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

struct GameOverView: View {
    @ObservedObject var viewModel: GameViewModel
    @AppStorage("isDarkMode") var isDarkMode = true
    
    var body: some View {
        let agentWins = viewModel.missions.filter { $0.status == .success }.count >= 3
        
        ZStack {
            (agentWins ? NeoColors.agent : NeoColors.infiltrator).opacity(0.1).edgesIgnoringSafeArea(.all)
            NeoColors.backgroundColor(isDark: isDarkMode).edgesIgnoringSafeArea(.all).opacity(0.8)
            
            VStack(spacing: 40) {
                Text("OPERATION CONCLUDED")
                    .font(.system(size: 12, weight: .black))
                    .foregroundColor(NeoColors.primary)
                
                VStack(spacing: 20) {
                    Text(agentWins ? "RESISTANCE VICTORIOUS" : "INFILTRATORS TRIUMPH")
                        .font(.system(size: 32, weight: .black))
                        .multilineTextAlignment(.center)
                        .foregroundColor(agentWins ? NeoColors.agent : NeoColors.infiltrator)
                    
                    Text(agentWins ? "THE UPRISING CONTINUES" : "THE RESISTANCE HAS FALLEN")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.gray)
                }
                .padding(40)
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .brutalBorder(color: agentWins ? NeoColors.agent : NeoColors.infiltrator, width: 6)
                .brutalShadow()
                
                VStack(alignment: .leading, spacing: 15) {
                    Text("INFILTRATOR ROSTER:")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(NeoColors.infiltrator)
                    
                    ForEach(viewModel.players.filter { $0.role == .infiltrator }) { spy in
                        Text(spy.name.uppercased())
                            .font(.system(size: 18, weight: .black))
                            .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .brutalBorder()
                .padding(.horizontal, 40)
                
                Button(action: { viewModel.resetGame() }) {
                    Text("NEW DEPLOYMENT")
                        .font(.system(size: 18, weight: .black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(NeoColors.primary)
                        .foregroundColor(.black)
                        .brutalBorder()
                        .brutalShadow()
                }
                .padding(.horizontal, 40)
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}
