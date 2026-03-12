//
//  StatusBar.swift
//  OI_Hackathon
//
//  Created by Fady philips on 2026-03-06.
//

import SwiftUI
import CoreLocation

struct StatusBar: View {
    @State private var currentTime = Date()
    @State private var temperature: String = "--°C"
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        HStack {
            // Left — Connected device
            Text("Connected to Fady's Galaxy")
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.6))
            
            Spacer()
            
            // Right — Temp, Date, Time
            HStack(spacing: 28) {
                Text(temperature)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(currentTime.formatted(.dateTime.day().month(.abbreviated)))
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                Text(currentTime.formatted(.dateTime.hour().minute()))
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .padding(.leading, 100)
        .padding(.trailing, 48)
        .padding(.vertical, 24)
//        .background(
//            LinearGradient(
//                colors: [
//                    .black.opacity(0.85),
//                    .black.opacity(0.4),
//                    .clear
//                ],
//                startPoint: .top,
//                endPoint: .bottom
//            )
//        )
        .background(
            ZStack {
                // Base gradient — black to transparent
                LinearGradient(
                    colors: [
                        .black.opacity(0.95),
                        .black.opacity(0.7),
                        .clear
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                
                // Dot grid pattern
                Canvas { context, size in
                    let dotSize: CGFloat = 2
                    let spacing: CGFloat = 12
                    
                    for x in stride(from: 0, to: size.width, by: spacing) {
                        for y in stride(from: 0, to: size.height, by: spacing) {
                            let rect = CGRect(x: x, y: y, width: dotSize, height: dotSize)
                            context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.15)))
                        }
                    }
                }
                // Fade the dots out toward the bottom too
                .mask(
                    LinearGradient(
                        colors: [.black, .black, .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            }
        )
        .onReceive(timer) { _ in
            currentTime = Date()
        }
        .task {
            await fetchWeather()
        }
    }
    
    func fetchWeather() async {
        // Toronto coordinates
        guard let url = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=43.6532&longitude=-79.3832&current=temperature_2m&temperature_unit=celsius") else { return }
        
        guard let (data, _) = try? await URLSession.shared.data(from: url) else { return }
        
        struct WeatherResponse: Codable {
            struct Current: Codable {
                let temperature_2m: Double
            }
            let current: Current
        }
        
        if let response = try? JSONDecoder().decode(WeatherResponse.self, from: data) {
            let temp = Int(response.current.temperature_2m)
            temperature = "\(temp)°C"
        }
    }
}

#Preview {
    StatusBar()
        .background(.black)
}
