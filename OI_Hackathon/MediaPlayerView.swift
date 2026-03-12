import SwiftUI

// MARK: - Data Model
struct Track: Identifiable {
    let id = UUID()
    let title: String
    let artist: String
    let duration: Double
    let imageName: String
}

let playlist: [Track] = [
    Track(title: "Something – Remastered 2009", artist: "The Beatles",              duration: 182, imageName: "abbey_road"),
    Track(title: "Tiny Dancer",                 artist: "Elton John",               duration: 235, imageName: "TD"),
    Track(title: "Stand By Me",                 artist: "Ben E. King",              duration: 178, imageName: "SBM"),
    Track(title: "Do I Wanna Know?",            artist: "Arctic Monkeys",           duration: 272, imageName: "Arctic_Monkeys_-_AM"),
    Track(title: "Redemption Song",             artist: "Bob Marley & The Wailers", duration: 227, imageName: "RS"),
]

// MARK: - MediaPlayerView
struct MediaPlayerView: View {
    @State private var currentIndex = 0
    @State private var isPlaying = true
    @State private var progress: Double = 0.41
    @State private var isShuffled = false
    @State private var isLiked = false
    @State private var elapsed: Double = 75
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var currentTrack: Track { playlist[currentIndex] }
    var upNext: [Track] { Array(playlist.dropFirst(currentIndex + 1).prefix(4)) }
    
    var body: some View {
            ZStack {
                Color.black.ignoresSafeArea()
                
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
                .ignoresSafeArea()
                
            HStack(alignment: .center, spacing: 0) {
                
                // MARK: Left Sidebar
                SidebarView()
                    .frame(width: 160, height: 489)
                    .padding(.leading, 40)
                
                // MARK: Track Info + Controls
                VStack(alignment: .leading, spacing: 0) {
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 10) {
                        Text(currentTrack.title)
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .frame(width: 460, height: 90, alignment: .topLeading)
                        
                        Text(currentTrack.artist)
                            .font(.system(size: 22, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    // Controls
                    HStack {
                        Spacer()
                        Button(action: { isShuffled.toggle() }) {
                            Image(systemName: "shuffle")
                                .font(.system(size: 32))
                                .foregroundColor(isShuffled ? .white : .gray)
                        }
                        Spacer()
                        Button(action: previous) {
                            Image(systemName: "backward.end.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.white)
                        }
                        Spacer()
                        Button(action: { isPlaying.toggle() }) {
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 48))
                                .foregroundColor(.white)
                        }
                        Spacer()
                        Button(action: next) {
                            Image(systemName: "forward.end.fill")
                                .font(.system(size: 36))
                                .foregroundColor(.white)
                        }
                        Spacer()
                        Button(action: { isLiked.toggle() }) {
                            Image(systemName: isLiked ? "heart.fill" : "heart")
                                .font(.system(size: 32))
                                .foregroundColor(isLiked ? .red : .gray)
                        }
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                    // Progress Bar
                    VStack(spacing: 8) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(.white.opacity(0.2))
                                    .frame(height: 4)
                                Capsule()
                                    .fill(.white)
                                    .frame(width: geo.size.width * progress, height: 4)
                            }
                            .contentShape(Rectangle())
                            .gesture(DragGesture(minimumDistance: 0).onChanged { val in
                                progress = max(0, min(1, val.location.x / geo.size.width))
                                elapsed = progress * currentTrack.duration
                            })
                        }
                        .frame(height: 4)
                        
                        HStack {
                            Text(formatTime(elapsed))
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                            Spacer()
                            Text(formatTime(currentTrack.duration))
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Spacer()
                }
                .padding(.leading, 48)
                .frame(width: 460, height: 489, alignment: .leading)
                
                // MARK: Album Art — truly centered
                ZStack {
                    Image(currentTrack.imageName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 420, height: 420)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                }
                .frame(maxWidth: .infinity)
                .frame(height: 489)
                
                // MARK: Up Next
                VStack(alignment: .leading, spacing: 28) {
                    Text("Up Next")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    ForEach(Array(upNext.enumerated()), id: \.element.id) { i, track in
                        Button(action: {
                            currentIndex = (currentIndex + 1 + i) % playlist.count
                            resetTrack()
                        }) {
                            HStack(spacing: 20) {
                                Image(track.imageName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 90, height: 90)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                
                                VStack(alignment: .leading, spacing: 6) {
                                    Text(track.title)
                                        .font(.system(size: 24, weight: .semibold))
                                        .foregroundColor(.white)
                                        .lineLimit(1)
                                    Text(track.artist)
                                        .font(.system(size: 18))
                                        .foregroundColor(.gray)
                                }
                                Spacer()
                            }
                        }
                    }
                    Spacer()
                }
                .frame(width: 460, height: 489)
//                .padding(.trailing, 60)
                
                // Invisible spacer matching left sidebar width
                Color.clear
                    .frame(width: 160)
                    .padding(.trailing, 40)
            }
            .frame(maxHeight: .infinity)
            .padding(.vertical, 40)
        }
        .onReceive(timer) { _ in
            guard isPlaying else { return }
            elapsed = min(elapsed + 1, currentTrack.duration)
            progress = elapsed / currentTrack.duration
            if elapsed >= currentTrack.duration { next() }
        }
    }
    func next() {
        currentIndex = (currentIndex + 1) % playlist.count
        resetTrack()
    }
    
    func previous() {
        if elapsed > 3 {
            resetTrack()
        } else {
            currentIndex = (currentIndex - 1 + playlist.count) % playlist.count
            resetTrack()
        }
    }
    
    func resetTrack() {
        elapsed = 0
        progress = 0
        isLiked = false
    }
    
    func formatTime(_ seconds: Double) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Sidebar
    struct SidebarView: View {
        @State private var pressedIndex: Int? = nil
        var body: some View {
            VStack(spacing: 24) {
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 36))
                        .foregroundColor(.white)
                        .frame(width: 54, height: 54)
                }
                
                Button(action: {}) {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 36))
                        .foregroundColor(.white)
                        .frame(width: 54, height: 54)
                }
                
                ForEach(0..<3) { i in
                    Image("album\(i + 1)")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 80, height: 80)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(color: .black.opacity(0.4), radius: 6, x: 0, y: 4)
                        .scaleEffect(pressedIndex == i ? 0.88 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: pressedIndex)
                        .onTapGesture {
                            pressedIndex = i
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                pressedIndex = nil
                            }
                        }
                }
                Spacer()
            }
            .frame(width: 100)
            .padding(.vertical, 24)
            .background {
                Capsule()
                    .glassEffect()
                    .opacity(0.6)
            }
        }
}


#Preview(traits: .landscapeLeft) {
    MediaPlayerView()
}
