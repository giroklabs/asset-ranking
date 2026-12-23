import SwiftUI

struct SplashView: View {
    var body: some View {
        ZStack {
            // Soft gradient background (White to very soft pinkish gray)
            LinearGradient(
                gradient: Gradient(colors: [Color.white, Color(red: 255/255, green: 245/255, blue: 247/255)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Wave background animation using TimelineView (Pink/Purple theme)
            TimelineView(.animation) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate
                
                ZStack {
                    // Deepest wave (slowest, lowest amplitude, Purple)
                    WaveShape(time: time, speed: 0.8, amplitude: 15, frequency: 1.2, percent: 0.32)
                        .fill(Color(red: 0.6, green: 0.3, blue: 0.9).opacity(0.4))
                    
                    // Middle wave (Medium, Pink-Purple mix)
                    WaveShape(time: time, speed: 1.2, amplitude: 12, frequency: 1.5, percent: 0.28)
                        .fill(Color(red: 0.8, green: 0.25, blue: 0.7).opacity(0.6))
                    
                    // Front wave (fastest, deepest color, Pink)
                    WaveShape(time: time, speed: 1.6, amplitude: 8, frequency: 1.8, percent: 0.24)
                        .fill(Color(red: 1.0, green: 0.2, blue: 0.5).opacity(0.85))
                }
            }
            .ignoresSafeArea(edges: .bottom)
            
            // Centered Logo Content
            VStack(spacing: 20) {
                Image("splash")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 140, height: 140)
                    .cornerRadius(28)
                    .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
            }
        }
    }
}

struct WaveShape: Shape {
    let time: Double
    let speed: Double
    let amplitude: CGFloat
    let frequency: Double
    let percent: Double
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let baseHeight = height * CGFloat(1.0 - percent)
        
        path.move(to: CGPoint(x: 0, y: height))
        path.addLine(to: CGPoint(x: 0, y: baseHeight))
        
        // Draw the sine wave
        for x in stride(from: 0, to: width + 5, by: 5) {
            let relativeX = x / width
            let phase = relativeX * 2.0 * .pi * frequency + CGFloat(time * speed)
            let y = baseHeight + sin(phase) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        path.addLine(to: CGPoint(x: width, y: height))
        path.closeSubpath()
        
        return path
    }
}

struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView()
    }
}
