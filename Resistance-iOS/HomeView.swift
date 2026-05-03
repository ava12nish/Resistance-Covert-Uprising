import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: GameViewModel
    let isDarkMode: Bool
    @State private var showHowToPlay = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // --- LOGO AREA ---
            ZStack {
                // Outer tactical ring
                Circle()
                    .stroke(NeoColors.primary.opacity(0.3), lineWidth: 2)
                    .frame(width: 180, height: 180)
                
                // Game Logo Placeholder (Instruct user to add asset)
                Image(systemName: "shield.lefthalf.filled")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .foregroundColor(NeoColors.primary)
                    .brutalShadow(color: NeoColors.primary.opacity(0.2), offset: 8)
                
                // Rotation scanner effect
                Circle()
                    .trim(from: 0, to: 0.2)
                    .stroke(NeoColors.primary, lineWidth: 4)
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(showHowToPlay ? 360 : 0))
                    .animation(.linear(duration: 4).repeatForever(autoreverses: false), value: showHowToPlay)
            }
            .padding(.bottom, 20)
            
            VStack(spacing: -5) {
                Text("RESISTANCE")
                    .font(.system(size: 42, weight: .black, design: .monospaced))
                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(NeoColors.surfaceColor(isDark: isDarkMode))
                    .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode))
                    .brutalShadow(color: NeoColors.primary.opacity(0.3))
                
                Text("COVERT UPRISING")
                    .font(.system(size: 14, weight: .black, design: .default))
                    .foregroundColor(.white)
                    .padding(.horizontal, 15)
                    .padding(.vertical, 6)
                    .background(NeoColors.primary)
                    .brutalBorder()
                    .offset(x: 30, y: 10)
            }
            .padding(.bottom, 60)
            
            VStack(spacing: 20) {
                Button(action: { 
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        viewModel.screen = .setup 
                    }
                }) {
                    HStack {
                        Image(systemName: "bolt.fill")
                        Text("INITIALIZE MISSION")
                            .font(.system(size: 18, weight: .black))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(NeoColors.primary)
                    .foregroundColor(.black)
                    .brutalBorder()
                    .brutalShadow()
                }
                
                Button(action: { showHowToPlay = true }) {
                    HStack {
                        Image(systemName: "book.fill")
                        Text("OPERATIONS MANUAL")
                            .font(.system(size: 16, weight: .black))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(NeoColors.surfaceColor(isDark: isDarkMode))
                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode))
                    .brutalBorder()
                    .brutalShadow()
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            Text("SECURE CONNECTION ESTABLISHED")
                .font(.system(size: 8, weight: .black))
                .tracking(2)
                .foregroundColor(NeoColors.primary.opacity(0.5))
                .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(NeoColors.backgroundColor(isDark: isDarkMode))
        .sheet(isPresented: $showHowToPlay) {
            HowToPlayView(isDarkMode: isDarkMode)
        }
    }
}

struct HowToPlayView: View {
    @Environment(\.dismiss) var dismiss
    let isDarkMode: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("OPERATIONS MANUAL")
                    .font(.system(size: 20, weight: .black))
                    .foregroundColor(.black)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .black))
                        .padding(8)
                        .background(Color.white)
                        .foregroundColor(.black)
                        .brutalBorder()
                }
            }
            .padding()
            .background(NeoColors.primary)
            .border(width: 3, edges: [.bottom], color: .black)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Group {
                        InstructionStep(number: "01", title: "IDENTIFICATION", text: "Pass the device. Each operative secretly confirms their role as an AGENT or an INFILTRATOR.", color: NeoColors.agent, isDarkMode: isDarkMode)
                        
                        InstructionStep(number: "02", title: "PROPOSAL", text: "The designated Leader proposes a tactical team. All operatives must VOTE to approve or reject.", color: NeoColors.primary, isDarkMode: isDarkMode)
                        
                        InstructionStep(number: "03", title: "EXECUTION", text: "Approved teams secretly execute the mission. Agents MUST succeed; Infiltrators may SABOTAGE.", color: NeoColors.infiltrator, isDarkMode: isDarkMode)
                        
                        InstructionStep(number: "04", title: "OBJECTIVE", text: "Victory is secured after 3 successful missions. Failure occurs after 3 sabotages or 5 proposal rejections.", color: NeoColors.warning, isDarkMode: isDarkMode)
                    }
                }
                .padding()
            }
            .background(NeoColors.backgroundColor(isDark: isDarkMode))
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }
}

struct InstructionStep: View {
    let number: String
    let title: String
    let text: String
    let color: Color
    let isDarkMode: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 15) {
            Text(number)
                .font(.system(size: 20, weight: .black))
                .frame(width: 44, height: 44)
                .background(color)
                .foregroundColor(.black)
                .brutalBorder()
                .brutalShadow(color: color.opacity(0.3), offset: 3)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 16, weight: .black))
                    .foregroundColor(color)
                Text(text)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(NeoColors.textColor(isDark: isDarkMode).opacity(0.8))
                    .lineSpacing(4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(NeoColors.surfaceColor(isDark: isDarkMode))
        .brutalBorder(color: NeoColors.textColor(isDark: isDarkMode).opacity(0.1), width: 1)
    }
}
