import SwiftUI

struct ClusterView: View {
    
    enum DriveMode: String, CaseIterable {
        case sport = "SPORT"
        case comfort = "COMFORT"
        case eco = "ECO"
        
        var color: Color {
            switch self {
            case .sport:   return Color(red: 0.855, green: 0.0, blue: 0.114)
            case .comfort: return Color(red: 0.0, green: 0.604, blue: 0.855)
            case .eco:     return Color(red: 0.0, green: 0.855, blue: 0.227)
            }
        }
    }

    @State private var driveMode: DriveMode = .sport
    @State private var speed: Double = 0
    @State private var rpm: Double = 0
    @State private var charge: Double = 72
    @State private var currentTime = Date()
    @State private var increasing = true
    @State private var leftSignal = false
    @State private var rightSignal = false
    @State private var signalBlink = false
    let signalTimer = Timer.publish(every: 0.5, on: .main, in: .common).autoconnect()

    let timer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()
    let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            // Background
            Color.black
                .ignoresSafeArea()

            // Dot pattern
            Canvas { context, size in
                let dotSize: CGFloat = 3
                let spacing: CGFloat = 16
                for x in stride(from: 0, to: size.width, by: spacing) {
                    for y in stride(from: 0, to: size.height, by: spacing) {
                        let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                        context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.15)))
                    }
                }
            }
            .ignoresSafeArea()
            
            // Turn signal arc
            TurnSignalArc(
                leftActive: leftSignal && signalBlink,
                rightActive: rightSignal && signalBlink
            )
            .frame(width: 1920, height: 300)
            .frame(maxHeight: .infinity, alignment: .top)
            .allowsHitTesting(false)

            // Tap zones — left and right halves
            HStack(spacing: 0) {
                // Left tap zone
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if leftSignal {
                            leftSignal = false
                        } else {
                            leftSignal = true
                            rightSignal = false
                        }
                    }

                // Right tap zone
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if rightSignal {
                            rightSignal = false
                        } else {
                            rightSignal = true
                            leftSignal = false
                        }
                    }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {

                // Top status bar
                HStack {
                    Spacer()
                    HStack(spacing: 24) {
                        Text("11°C")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        Text(currentTime.formatted(.dateTime.day().month(.abbreviated)))
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white.opacity(0.7))
                        Text(currentTime.formatted(.dateTime.hour().minute()))
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                }
                .padding(.top, 24)
                .padding(.bottom, 8)
                .frame(height: 80)

                // Thin line under status bar
                HStack {
                    Spacer()
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [.clear, .white.opacity(0.3), .white.opacity(0.3), .clear],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: 600, height: 0.5)
                    Spacer()
                }
                .padding(.bottom, 8)

                // Main gauge area
                ZStack {

                    GaugeCircle(value: rpm / 8000, size: 440, lineWidth: 8, color: driveMode.color)
                        .offset(x: -400, y: 240)

                    GaugeCircle(value: charge / 100, size: 440, lineWidth: 8, color: driveMode.color, reversed: true)
                        .offset(x: 400, y: 240)

                    // Opaque backing circle behind main dial
                    Circle()
                        .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                        .frame(width: 720, height: 750)
                        .offset(y: 160)

                    // Main speedometer — center
                    GaugeCircle(value: speed / 260, size: 750, lineWidth: 8, color: driveMode.color)
                        .offset(y: 160)

                    // RPM label
                    VStack(spacing: 2) {
                        HStack(alignment: .lastTextBaseline, spacing: 2) {
                            Text(String(format: "%.1f", rpm / 1000))
                                .font(.system(size: 70, weight: .light))
                                .foregroundColor(.white)
                                .monospacedDigit()
                            Text("k")
                                .font(.system(size: 28, weight: .light))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        Text("RPM")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                            .tracking(3)
                    }
                    .offset(x: -440, y: 220)

                    // Charge label
                    VStack(spacing: 2) {
                        HStack(alignment: .lastTextBaseline, spacing: 2) {
                            Text("\(Int(charge))")
                                .font(.system(size: 70, weight: .bold))
                                .foregroundColor(.white)
                                .monospacedDigit()
                            Text("%")
                                .font(.system(size: 28, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        Text("CHARGE")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                            .tracking(3)
                    }
                    .offset(x: 440, y: 220)

                    // Speed number + labels
                    VStack(spacing: 0) {
                        Spacer()
                        
                        Text("\(Int(speed))")
                            .font(.system(size: 130, weight: .thin))
                            .foregroundColor(.white)
                            .monospacedDigit()
                            .frame(width: 300, alignment: .center)
                            .contentTransition(.numericText())
                            .animation(.easeInOut(duration: 0.1), value: Int(speed))
                        
                        Text("KM/H")
                            .font(.system(size: 32, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                            .tracking(5)
                            .padding(.top, 4)
                        
                        Spacer()
                        
                        // Drive mode selector — pinned to bottom
                        // Drive mode toggle button
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                let all = DriveMode.allCases
                                let currentIndex = all.firstIndex(of: driveMode)!
                                driveMode = all[(currentIndex + 1) % all.count]
                            }
                        }) {
                            Text(driveMode.rawValue)
                                .font(.system(size: 22, weight: .black))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(driveMode.color))
                        }
                        .padding(.bottom, 24)
                        .offset(y: -30)
                    }
                    .frame(width: 300, height: 500)
                    .offset(y: 130)
                }
                .frame(maxWidth: .infinity, maxHeight: 560)

                // Bottom bar
                HStack {
                    HStack(spacing: 4) {
                        Text("RANGE")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                            .tracking(2)
                        Text("223km")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .padding(.leading, 56)

                    Spacer()

                    HStack(spacing: 16) {
                        ForEach(["P", "R", "N"], id: \.self) { gear in
                            Text(gear)
                                .font(.system(size: 38, weight: .regular))
                                .foregroundColor(.white.opacity(0.3))
                        }
                        Text("DRIVE")
                            .font(.system(size: 38, weight: .black))
                            .foregroundColor(.white)
                        Text("M")
                            .font(.system(size: 38, weight: .regular))
                            .foregroundColor(.white.opacity(0.3))
                    }
                    .padding(.trailing, 36)
                }
                .padding(.bottom, 10)
                .zIndex(10)            }
        }
        .frame(width: 1920, height: 720)
        .clipped()
        .onReceive(timer) { _ in
            simulateDriving()
        }
        .onReceive(clockTimer) { _ in
            currentTime = Date()
        }
        .onReceive(signalTimer) { _ in
            if leftSignal || rightSignal {
                withAnimation(.easeInOut(duration: 0.15)) {
                    signalBlink.toggle()
                }
            } else {
                signalBlink = false
            }
        }    }

    func simulateDriving() {
        let targetSpeed: Double = increasing ? 160 : 25
        let targetRPM: Double = increasing ? 5500 : 1000

        speed += (targetSpeed - speed) * 0.015
        rpm += (targetRPM - rpm) * 0.015

        if abs(speed - targetSpeed) < 1.5 {
            increasing.toggle()
        }
    }
}

// MARK: - Gauge Circle
struct GaugeCircle: View {
    let value: Double
    let size: CGFloat
    let lineWidth: CGFloat
    var color: Color = Color(red: 0.9, green: 0.07, blue: 0.07)
    var reversed: Bool = false

    let startAngle: Double = 150
    let sweepAngle: Double = 240
    let gap: CGFloat = 12

    var body: some View {
        ZStack {
            ZStack {
                Circle()
                    .trim(from: 0, to: CGFloat(sweepAngle / 360))
                    .stroke(
                        Color.white.opacity(0.08),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .frame(width: size - lineWidth, height: size - lineWidth)
                    .rotationEffect(.degrees(startAngle))

                Circle()
                    .trim(
                        from: reversed ? 1 - max(0, min(1, value)) * CGFloat(sweepAngle / 360) : 0,
                        to: reversed ? 1 : max(0, min(1, value)) * CGFloat(sweepAngle / 360)
                    )
                    .stroke(
                            LinearGradient(
                                colors: [color.opacity(0.6), color],
                                startPoint: .leading,
                                endPoint: .trailing
                            ),
                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                    )
                    .frame(width: size - lineWidth, height: size - lineWidth)
                    .rotationEffect(.degrees(startAngle))
                    .animation(.easeInOut(duration: 0.15), value: value)
            }
            .background(
                Circle()
                    .glassEffect()
                    .opacity(0.4)
                    .frame(width: size + lineWidth, height: size + lineWidth)
            )

            let innerSize = size - (lineWidth * 2) - (gap * 2)
            Circle()
                .frame(width: innerSize, height: innerSize)
                .glassEffect(in: Circle())
                .opacity(0.7)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Turn Signal Arc
struct TurnSignalArc: View {
    let leftActive: Bool
    let rightActive: Bool
    let color: Color = Color(red: 1.0, green: 0.6, blue: 0.0)

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let mid = w * 0.5

            ZStack {
                // Base arc left — dim
                Path { path in
                    path.move(to: CGPoint(x: -300, y: h * 0.8))
                    path.addCurve(
                        to: CGPoint(x: mid - 175, y: h * 0.2),
                        control1: CGPoint(x: w * 0.05, y: h * 0.2),
                        control2: CGPoint(x: w * 0.3, y: h * 0.1)
                    )
                }
                .stroke(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

                // Base arc right — dim
                Path { path in
                    path.move(to: CGPoint(x: mid + 175, y: h * 0.2))
                    path.addCurve(
                        to: CGPoint(x: w + 300, y: h * 0.8),
                        control1: CGPoint(x: w * 0.7, y: h * 0.1),
                        control2: CGPoint(x: w * 0.95, y: h * 0.2)
                    )
                }
                .stroke(Color.white.opacity(0.12), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))

                // Left signal — lit
                if leftActive {
                    Path { path in
                        path.move(to: CGPoint(x: -300, y: h * 0.8))
                        path.addCurve(
                            to: CGPoint(x: mid - 175, y: h * 0.2),
                            control1: CGPoint(x: w * 0.05, y: h * 0.2),
                            control2: CGPoint(x: w * 0.3, y: h * 0.1)
                        )
                    }
                    .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .shadow(color: color.opacity(0.9), radius: 12)
                }

                // Right signal — lit
                if rightActive {
                    Path { path in
                        path.move(to: CGPoint(x: mid + 175, y: h * 0.2))
                        path.addCurve(
                            to: CGPoint(x: w + 300, y: h * 0.8),
                            control1: CGPoint(x: w * 0.7, y: h * 0.1),
                            control2: CGPoint(x: w * 0.95, y: h * 0.2)
                        )
                    }
                    .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .shadow(color: color.opacity(0.9), radius: 12)
                }
            }
        }
    }
}
#Preview(traits: .landscapeLeft) {
    ClusterView()
        .frame(width: 1920, height: 720)
}
