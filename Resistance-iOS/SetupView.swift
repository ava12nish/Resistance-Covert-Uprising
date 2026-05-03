import SwiftUI

struct SetupView: View {
    @ObservedObject var viewModel: GameViewModel
    @AppStorage("isDarkMode") var isDarkMode = true
    @State private var newPlayerName: String = ""
    
    var body: some View {
        ZStack(alignment: .top) {
            NeoColors.backgroundColor(isDark: isDarkMode).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header (Navigation context handled in ContentView shared header usually, 
                // but Setup has its own sub-header for the title)
                HStack {
                    Button(action: { 
                        hideKeyboard()
                        viewModel.screen = .home 
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .black))
                            .frame(width: 20, height: 20)
                            .padding(8)
                            .background(NeoColors.surfaceColor(isDark: isDarkMode))
                            .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                            .brutalBorder(width: 2)
                    }
                    
                    Spacer()
                    
                    Text("SETUP")
                        .font(.system(size: 20, weight: .black))
                        .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                    
                    Spacer()
                    
                    Color.clear.frame(width: 36, height: 36).padding(8)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .border(width: 2, edges: [.bottom], color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("ADD PLAYERS")
                                .font(.system(size: 12, weight: .black))
                                .foregroundColor(NeoColors.primary)
                            
                            HStack {
                                TextField("", text: $newPlayerName, prompt: Text("Name...").foregroundColor(.gray))
                                    .padding()
                                    .background(isDarkMode ? Color(white: 0.15) : Color.white)
                                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                                    .font(.headline.bold())
                                    .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.2))
                                    .submitLabel(.go)
                                    .onSubmit(addPlayer)
                                
                                Button(action: addPlayer) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 20, weight: .black))
                                        .padding()
                                        .background(NeoColors.primary)
                                        .foregroundColor(.black)
                                        .brutalBorder()
                                        .brutalShadow(offset: 2)
                                }
                            }
                        }
                        .padding()
                        .background(NeoColors.surfaceColor(isDark: isDarkMode))
                        .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
                        
                        VStack(spacing: 12) {
                            ForEach(viewModel.players) { player in
                                HStack {
                                    Text(player.name.uppercased())
                                        .font(.system(size: 16, weight: .black))
                                    Spacer()
                                    Button(action: { removePlayer(player) }) {
                                        Image(systemName: "trash.fill")
                                            .foregroundColor(NeoColors.infiltrator)
                                            .padding(10)
                                            .background(NeoColors.surfaceColor(isDark: isDarkMode))
                                            .brutalBorder(width: 2)
                                    }
                                }
                                .padding()
                                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                                .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                                .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.2))
                                .brutalShadow(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.05), offset: 2)
                            }
                            
                            if viewModel.players.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "person.3.fill")
                                        .font(.system(size: 48))
                                        .foregroundColor(NeoColors.primary.opacity(0.3))
                                    Text("5 - 10 PLAYERS REQUIRED")
                                        .font(.system(size: 12, weight: .black))
                                        .foregroundColor(NeoColors.primary.opacity(0.5))
                                }
                                .padding(.vertical, 50)
                            }
                        }
                    }
                    .padding(20)
                }
                .onTapGesture { hideKeyboard() }
                
                VStack(spacing: 16) {
                    HStack {
                        Text("INFILTRATORS")
                            .font(.system(size: 14, weight: .black))
                        Spacer()
                        HStack(spacing: 16) {
                            Button(action: { if viewModel.spyCount > 1 { viewModel.spyCount -= 1 } }) {
                                Text("-")
                                    .font(.title3.bold())
                                    .frame(width: 40, height: 40)
                                    .background(NeoColors.surfaceColor(isDark: isDarkMode))
                                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                                    .brutalBorder()
                            }
                            
                            Text("\(viewModel.spyCount)")
                                .font(.system(size: 24, weight: .black))
                                .foregroundColor(NeoColors.infiltrator)
                                .frame(width: 32)
                            
                            Button(action: { if viewModel.spyCount < viewModel.players.count - 1 { viewModel.spyCount += 1 } }) {
                                Text("+")
                                    .font(.title3.bold())
                                    .frame(width: 40, height: 40)
                                    .background(NeoColors.surfaceColor(isDark: isDarkMode))
                                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                                    .brutalBorder()
                            }
                        }
                    }
                    .padding()
                    .background(NeoColors.warning)
                    .foregroundColor(.black)
                    .brutalBorder()
                    .brutalShadow(offset: 2)
                    
                    Button(action: { 
                        hideKeyboard()
                        viewModel.startGame() 
                    }) {
                        HStack {
                            Image(systemName: "bolt.fill")
                            Text("START MISSION")
                        }
                        .font(.system(size: 20, weight: .black))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(viewModel.players.count >= 5 ? NeoColors.primary : Color.gray.opacity(0.3))
                        .foregroundColor(.black)
                        .brutalBorder()
                        .brutalShadow()
                    }
                    .disabled(viewModel.players.count < 5)
                }
                .padding(20)
                .background(NeoColors.surfaceColor(isDark: isDarkMode))
                .border(width: 2, edges: [.top], color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1))
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
    
    func addPlayer() {
        guard !newPlayerName.isEmpty else { return }
        withAnimation(.spring()) {
            viewModel.players.append(Player(name: newPlayerName))
            newPlayerName = ""
            let config = GameConfig.config(for: viewModel.players.count)
            viewModel.spyCount = config.spyCount
        }
    }
    
    func removePlayer(_ player: Player) {
        withAnimation(.spring()) {
            viewModel.players.removeAll { $0.id == player.id }
            let config = GameConfig.config(for: viewModel.players.count)
            viewModel.spyCount = config.spyCount
        }
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
