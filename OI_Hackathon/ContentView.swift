import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var isNavExpanded = true
    @State private var showingCluster = false

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {

                // Full 3840x720 canvas
                HStack(spacing: 0) {

                    // LEFT — Instrument Cluster (1920x720)
                    ClusterView()
                        .frame(width: 1920, height: 720)

                    // RIGHT — Infotainment (1920x720)
                    ZStack(alignment: .bottom) {
                        Color.black.ignoresSafeArea()

                        Group {
                            switch selectedTab {
                            case 0: MapView()
                            case 1: DashboardView()
                            case 2: MediaPlayerView()
                            default: DashboardView()
                            }
                        }
                        .ignoresSafeArea()

                        VStack {
                            StatusBar()
                            Spacer()
                        }

                        // Bottom Nav Bar
                        VStack(spacing: 0) {
                            if isNavExpanded {
                                HStack(spacing: 48) {
                                    NavButton(icon: "map.fill",    label: "Map",     index: 0, selected: $selectedTab)
                                    NavButton(icon: "house.fill",  label: "Home",    index: 1, selected: $selectedTab)
                                    NavButton(icon: "music.note",  label: "Media",   index: 2, selected: $selectedTab)
                                }
                                .padding(.horizontal, 40)
                                .padding(.vertical, 16)
                                .glassEffect(in: RoundedRectangle(cornerRadius: 32))
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                                .gesture(
                                    DragGesture(minimumDistance: 20)
                                        .onEnded { value in
                                            if value.translation.height > 20 {
                                                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                                    isNavExpanded = false
                                                }
                                            }
                                        }
                                )
                            } else {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(.white.opacity(0.5))
                                    .frame(width: 120, height: 5)
                                    .padding(.vertical, 8)
                                    .gesture(
                                        DragGesture(minimumDistance: 20)
                                            .onEnded { value in
                                                if value.translation.height < -20 {
                                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                                        isNavExpanded = true
                                                    }
                                                }
                                            }
                                    )
                                    .onTapGesture {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                            isNavExpanded = true
                                        }
                                    }
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                        .padding(.bottom, 20)

                        // 3 finger swipe
                        ThreeFingerSwipeGesture(
                            onSwipeLeft: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    selectedTab = min(selectedTab + 1, 2)
                                }
                            },
                            onSwipeRight: {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    selectedTab = max(selectedTab - 1, 0)
                                }
                            }
                        )
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                    }
                    .frame(width: 1920, height: 720)
                }
                .frame(width: 3840, height: 720)
                .offset(x: showingCluster ? 960 : -960)
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: showingCluster)
                .scaleEffect(scaleToFit(geometry))
                .frame(width: geometry.size.width, height: geometry.size.height)

                // Switch buttons — in the black bars outside canvas
                VStack {
                    Spacer()
                    HStack {
                        Button(action: {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                showingCluster = true
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "gauge.with.needle")
                                Text("Cluster")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundColor(showingCluster ? .white : .gray)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(showingCluster ? Color.white.opacity(0.2) : Color.white.opacity(0.05))
                            .clipShape(Capsule())
                        }

                        Spacer()

                        Button(action: {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                showingCluster = false
                            }
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "car.fill")
                                Text("Infotainment")
                                    .font(.system(size: 12, weight: .semibold))
                            }
                            .foregroundColor(!showingCluster ? .white : .gray)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(!showingCluster ? Color.white.opacity(0.2) : Color.white.opacity(0.05))
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                }
            }
        }
        .background(.black)
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    func scaleToFit(_ geometry: GeometryProxy) -> CGFloat {
        let scaleX = geometry.size.width / 1920
        let scaleY = geometry.size.height / 720
        return min(scaleX, scaleY)
    }
}

struct NavButton: View {
    let icon: String
    let label: String
    let index: Int
    @Binding var selected: Int

    var body: some View {
        Button(action: { selected = index }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                Text(label)
                    .font(.system(size: 10))
            }
            .foregroundColor(selected == index ? .white : .gray)
            .frame(width: 56, height: 44)
        }
    }
}

#Preview(traits: .landscapeLeft) {
    ContentView()
}
