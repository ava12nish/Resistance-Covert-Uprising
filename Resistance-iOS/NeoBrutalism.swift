import SwiftUI

// --- DESIGN SYSTEM ---

struct BrutalShadow: ViewModifier {
    var color: Color = .black
    var offset: CGFloat = 4
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 0)
                    .fill(color)
                    .offset(x: offset, y: offset)
            )
    }
}

extension View {
    func brutalBorder(color: Color = .black, width: CGFloat = 3) -> some View {
        self.border(color, width: width)
    }
    
    func brutalShadow(color: Color = .black, offset: CGFloat = 4) -> some View {
        self.modifier(BrutalShadow(color: color, offset: offset))
    }
    
    func border(width: CGFloat, edges: [Edge], color: Color) -> some View {
        overlay(EdgeBorder(width: width, edges: edges).foregroundColor(color))
    }
}

struct EdgeBorder: Shape {
    var width: CGFloat
    var edges: [Edge]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for edge in edges {
            var x: CGFloat {
                switch edge {
                case .top, .bottom, .leading: return rect.minX
                case .trailing: return rect.maxX - width
                }
            }
            var y: CGFloat {
                switch edge {
                case .top, .leading, .trailing: return rect.minY
                case .bottom: return rect.maxY - width
                }
            }
            var w: CGFloat {
                switch edge {
                case .top, .bottom: return rect.width
                case .leading, .trailing: return width
                }
            }
            var h: CGFloat {
                switch edge {
                case .top, .bottom: return width
                case .leading, .trailing: return rect.height
                }
            }
            path.addRect(CGRect(x: x, y: y, width: w, height: h))
        }
        return path
    }
}

// --- COLORS & THEME ---

struct NeoColors {
    // Shared tactical colors
    static let primary = Color(red: 0/255, green: 245/255, blue: 255/255) // Night Vision Cyan
    static let agent = Color(red: 16/255, green: 185/255, blue: 129/255)   // Emerald Green
    static let infiltrator = Color(red: 255/255, green: 49/255, blue: 49/255) // Crimson Red
    static let warning = Color(red: 245/255, green: 158/255, blue: 11/255) // Amber
    
    // Dynamic theme colors
    @ViewBuilder static func background(isDark: Bool) -> some View {
        isDark ? Color(red: 10/255, green: 10/255, blue: 10/255) : Color(red: 255/255, green: 253/255, blue: 245/255)
    }
    
    static func backgroundColor(isDark: Bool) -> Color {
        isDark ? Color(red: 10/255, green: 10/255, blue: 10/255) : Color(red: 255/255, green: 253/255, blue: 245/255)
    }
    
    static func surfaceColor(isDark: Bool) -> Color {
        isDark ? Color(red: 26/255, green: 26/255, blue: 26/255) : Color.white
    }
    
    static func textColor(isDark: Bool) -> Color {
        isDark ? .white : .black
    }
}

// --- COMPONENTS ---

struct BrutalCard<Content: View>: View {
    let content: Content
    let backgroundColor: Color
    
    init(backgroundColor: Color = .white, @ViewBuilder content: () -> Content) {
        self.backgroundColor = backgroundColor
        self.content = content()
    }
    
    var body: some View {
        content
            .padding()
            .background(backgroundColor)
            .brutalBorder()
            .brutalShadow()
    }
}
