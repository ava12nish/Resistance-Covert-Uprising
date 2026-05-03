import SwiftUI

struct ContentView: View {
    @StateObject var viewModel = GameViewModel()
    @AppStorage("isDarkMode") var isDarkMode = true
    @State private var showInfo = false
    
    var body: some View {
        ZStack {
            // Full screen background
            NeoColors.backgroundColor(isDark: isDarkMode)
                .edgesIgnoringSafeArea(.all)
                .animation(.easeInOut, value: isDarkMode)
            
            VStack(spacing: 0) {
                // Shared Tactical Header (only for Home/Setup)
                if viewModel.screen == .home || viewModel.screen == .setup {
                    header
                }
                
                switch viewModel.screen {
                case .home:
                    HomeView(viewModel: viewModel, isDarkMode: isDarkMode)
                case .setup:
                    SetupView(viewModel: viewModel)
                case .reveal:
                    RoleRevealView(viewModel: viewModel)
                case .game:
                    GameView(viewModel: viewModel)
                case .result:
                    ResultView(viewModel: viewModel)
                case .gameOver:
                    GameOverView(viewModel: viewModel)
                }
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .sheet(isPresented: $showInfo) {
            AboutView(isDarkMode: isDarkMode)
        }
    }
    
    var header: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "shield.fill")
                    .foregroundColor(NeoColors.primary)
                Text("RESISTANCE")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
            }
            
            Spacer()
            
            HStack(spacing: 15) {
                Button(action: { showInfo = true }) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18, weight: .black))
                        .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                        .frame(width: 44, height: 44) // Unified size
                        .background(NeoColors.surfaceColor(isDark: isDarkMode))
                        .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.2), width: 2)
                }
                
                Button(action: { isDarkMode.toggle() }) {
                    Image(systemName: isDarkMode ? "sun.max.fill" : "moon.fill")
                        .font(.system(size: 18, weight: .black))
                        .foregroundColor(isDarkMode ? .yellow : .indigo)
                        .frame(width: 44, height: 44) // Unified size
                        .background(NeoColors.surfaceColor(isDark: isDarkMode))
                        .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.2), width: 2)
                }
            }
        }
        .padding(.horizontal)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(NeoColors.backgroundColor(isDark: isDarkMode).opacity(0.8))
        .border(width: 2, edges: [.bottom], color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
    }
}

struct AboutView: View {
    @Environment(\.dismiss) var dismiss
    let isDarkMode: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("ABOUT THE MISSION")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.black)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .black))
                        .padding(10)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .brutalBorder()
                }
            }
            .padding()
            .background(NeoColors.primary)
            .border(width: 3, edges: [.bottom], color: .black)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("RESISTANCE: COVERT UPRISING")
                            .font(.system(size: 24, weight: .black))
                        Text("VERSION 1.0.0")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(NeoColors.primary)
                    }
                    
                    Text("A social deduction game designed for face-to-face tactical operations. Identify the infiltrators, complete the missions, and secure the uprising.")
                        .font(.system(size: 16, weight: .medium))
                        .lineSpacing(6)
                    
                    VStack(alignment: .leading, spacing: 15) {
                        Label("PRIVACY-FIRST", systemImage: "shield.checkered")
                            .font(.system(size: 14, weight: .black))
                        Text("This game is played entirely offline. No data leaves your device. No accounts. No tracking.")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .brutalBorder(color: .white.opacity(0.1), width: 1)
                    
                    Spacer(minLength: 40)
                    
                    Text("© 2026 AVANISH SAMALA")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .padding(30)
            }
            .background(NeoColors.backgroundColor(isDark: isDarkMode))
            .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}
