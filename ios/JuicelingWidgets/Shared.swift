import SwiftUI

let appGroup = "group.com.kahramanapp.juiceling"
let sharedDefault = UserDefaults(suiteName: appGroup)!

extension Color {
  init(hex: String, fallback: Color = .green) {
    var s = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
    if s.count == 8 { s = String(s.dropFirst(2)) }
    guard s.count == 6, let v = UInt64(s, radix: 16) else { self = fallback; return }
    self = Color(
      red: Double((v >> 16) & 0xFF) / 255,
      green: Double((v >> 8) & 0xFF) / 255,
      blue: Double(v & 0xFF) / 255
    )
  }
}

/// Neon battery glyph used by the Live Activity and widgets.
struct NeonBattery: View {
  let level: Double
  let accent: Color
  let accent2: Color
  var cells: Int = 4

  var body: some View {
    GeometryReader { geo in
      let w = geo.size.width, h = geo.size.height
      let lit = Int((level * Double(cells)).rounded(.up))
      VStack(spacing: h * 0.03) {
        RoundedRectangle(cornerRadius: w * 0.06)
          .fill(accent.opacity(0.8))
          .frame(width: w * 0.36, height: h * 0.07)
        ZStack {
          RoundedRectangle(cornerRadius: w * 0.18)
            .stroke(accent, lineWidth: max(1.5, w * 0.06))
            .shadow(color: accent.opacity(0.9), radius: w * 0.12)
          VStack(spacing: h * 0.035) {
            ForEach((0..<cells).reversed(), id: \.self) { i in
              RoundedRectangle(cornerRadius: w * 0.08)
                .fill(
                  i < lit
                    ? AnyShapeStyle(LinearGradient(colors: [accent2, accent], startPoint: .leading, endPoint: .trailing))
                    : AnyShapeStyle(Color.white.opacity(0.08))
                )
                .shadow(color: i < lit ? accent.opacity(0.8) : .clear, radius: w * 0.08)
            }
          }
          .padding(w * 0.14)
        }
      }
      .frame(width: w, height: h)
    }
  }
}
