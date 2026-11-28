import SwiftUI

enum TeknoNusColors {
    static let navyDarkBg = Color(red: 6/255, green: 11/255, blue: 25/255)
    static let navyCardSurface = Color(red: 15/255, green: 23/255, blue: 42/255)
    static let electricBlue = Color(red: 0/255, green: 210/255, blue: 255/255)
    static let cyberBlue = Color(red: 37/255, green: 99/255, blue: 235/255)
    static let statusGreen = Color(red: 16/255, green: 185/255, blue: 129/255)
    static let statusRed = Color(red: 239/255, green: 68/255, blue: 68/255)
    static let statusYellow = Color(red: 245/255, green: 158/255, blue: 11/255)
}

struct TeknoNusLogo: View {
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [TeknoNusColors.cyberBlue, TeknoNusColors.electricBlue],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Path { path in
                let w = size
                let h = size
                path.move(to: CGPoint(x: w * 0.20, y: h * 0.30))
                path.addLine(to: CGPoint(x: w * 0.50, y: h * 0.30))
                path.move(to: CGPoint(x: w * 0.35, y: h * 0.30))
                path.addLine(to: CGPoint(x: w * 0.35, y: h * 0.72))

                path.move(to: CGPoint(x: w * 0.54, y: h * 0.72))
                path.addLine(to: CGPoint(x: w * 0.54, y: h * 0.30))
                path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.72))
                path.addLine(to: CGPoint(x: w * 0.78, y: h * 0.30))
            }
            .stroke(
                TeknoNusColors.navyDarkBg,
                style: StrokeStyle(lineWidth: size * 0.11, lineCap: .round, lineJoin: .round)
            )

            Circle()
                .fill(Color.white)
                .frame(width: size * 0.09, height: size * 0.09)
                .position(x: size * 0.78, y: size * 0.30)
        }
        .frame(width: size, height: size)
    }
}